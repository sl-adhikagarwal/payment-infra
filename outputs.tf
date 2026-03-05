output "ec2_public_ip" {
  description = "Public IP of the Payment EC2 instance"
  value       = aws_eip.payment.public_ip
}

output "ecr_backend_url" {
  description = "ECR repository URL for payment-backend"
  value       = aws_ecr_repository.payment_backend.repository_url
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i payment-dev.pem ubuntu@${aws_eip.payment.public_ip}"
}

output "private_key_pem" {
  description = "Private SSH key (save to payment-dev.pem)"
  value       = tls_private_key.payment.private_key_pem
  sensitive   = true
}

output "aws_account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}
