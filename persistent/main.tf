data "aws_caller_identity" "current" {}

locals {
  ecr_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep only the last 5 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 5
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# -----------------------------------------------------------------------------
# ECR Repositories (Primary: us-east-1, Secondary: us-east-2)
# -----------------------------------------------------------------------------
resource "aws_ecr_repository" "primary" {
  name                 = "${var.project_name}-api"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "primary" {
  repository = aws_ecr_repository.primary.name
  policy     = local.ecr_lifecycle_policy
}

resource "aws_ecr_repository" "secondary" {
  provider             = aws.secondary
  name                 = "${var.project_name}-api"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "secondary" {
  provider   = aws.secondary
  repository = aws_ecr_repository.secondary.name
  policy     = local.ecr_lifecycle_policy
}

# -----------------------------------------------------------------------------
# DynamoDB Global Table (Primary: us-east-1, Replica: us-east-2)
# -----------------------------------------------------------------------------
resource "aws_dynamodb_table" "items" {
  name             = "${var.project_name}-items"
  billing_mode     = "PAY_PER_REQUEST"
  hash_key         = "id"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "id"
    type = "S"
  }

  replica {
    region_name = "us-east-2"
  }
}

# -----------------------------------------------------------------------------
# Route 53 Public Hosted Zone
# -----------------------------------------------------------------------------
resource "aws_route53_zone" "main" {
  name = var.domain_name
}

# -----------------------------------------------------------------------------
# App IAM Role for EKS Pod Identity (Scoped to DynamoDB Table Only)
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "app_pod_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  name               = "${var.project_name}-app-pod-role"
  assume_role_policy = data.aws_iam_policy_document.app_pod_trust.json
}

data "aws_iam_policy_document" "app_dynamodb" {
  statement {
    sid    = "DynamoDBReadWrite"
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:UpdateItem",
      "dynamodb:DeleteItem",
      "dynamodb:DescribeTable",
    ]
    resources = [
      aws_dynamodb_table.items.arn,
      "arn:aws:dynamodb:us-east-2:${data.aws_caller_identity.current.account_id}:table/${aws_dynamodb_table.items.name}",
    ]
  }
}

resource "aws_iam_role_policy" "app_dynamodb" {
  name   = "${var.project_name}-app-dynamodb-policy"
  role   = aws_iam_role.app.id
  policy = data.aws_iam_policy_document.app_dynamodb.json
}
