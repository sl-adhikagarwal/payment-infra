resource "aws_ecr_repository" "payment_backend" {
  name                 = "payment-backend"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = false
  }
}

# Keep only last 10 images to save storage costs
resource "aws_ecr_lifecycle_policy" "payment_backend" {
  repository = aws_ecr_repository.payment_backend.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = {
        type = "expire"
      }
    }]
  })
}
