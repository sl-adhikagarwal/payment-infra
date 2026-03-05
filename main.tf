terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

# --- SSH Key Pair ---

resource "tls_private_key" "payment" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "payment" {
  key_name   = var.key_name
  public_key = tls_private_key.payment.public_key_openssh
}

# --- Security Group ---

resource "aws_security_group" "payment" {
  name        = "payment-${var.environment}-sg"
  description = "Security group for Payment service ${var.environment}"

  # SSH — restricted to allowed IPs only
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidrs
    description = "SSH access (restricted)"
  }

  # Payment API — only accessible from orchard backend EC2
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = var.allowed_api_cidrs
    description = "Payment API (internal only - orchard backend)"
  }

  # Stripe webhooks — Stripe's IP ranges need to reach this
  # https://docs.stripe.com/ips
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS for Stripe webhooks"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound"
  }

  tags = {
    Name        = "payment-${var.environment}-sg"
    Environment = var.environment
  }
}

# --- EC2 Instance ---

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "payment" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.payment.key_name
  vpc_security_group_ids = [aws_security_group.payment.id]

  user_data = file("${path.module}/userdata.sh")

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name        = "payment-${var.environment}"
    Environment = var.environment
  }
}

# --- Elastic IP ---

resource "aws_eip" "payment" {
  instance = aws_instance.payment.id
  domain   = "vpc"

  tags = {
    Name        = "payment-${var.environment}-eip"
    Environment = var.environment
  }
}
