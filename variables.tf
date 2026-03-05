variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Name for the SSH key pair"
  type        = string
  default     = "payment-dev"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH (your IP + orchard EC2)"
  type        = list(string)
  default     = ["13.204.15.133/32"]
}

variable "allowed_api_cidrs" {
  description = "CIDR blocks allowed to access Payment API port 8000 (orchard backend EC2 only)"
  type        = list(string)
  default     = ["13.204.15.133/32"]
}
