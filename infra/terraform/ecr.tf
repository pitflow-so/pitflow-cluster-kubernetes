resource "aws_ecr_repository" "shared" {
  name                 = var.ecr_repository_name
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "shared" {
  repository = aws_ecr_repository.shared.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep the 10 most recent backend images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["backend-"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Keep the 10 most recent registry images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["registry-"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 3
        description  = "Keep the 10 most recent inventory images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["inventory-"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 100
        description  = "Remove untagged images after one day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

output "ecr_repository_url" {
  description = "URL do repositório ECR compartilhado"
  value       = aws_ecr_repository.shared.repository_url
}

moved {
  from = aws_ecr_repository.backend
  to   = aws_ecr_repository.shared
}
