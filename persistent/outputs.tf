output "ecr_repo_primary_url" {
  description = "ECR repository URL in us-east-1."
  value       = aws_ecr_repository.primary.repository_url
}

output "ecr_repo_secondary_url" {
  description = "ECR repository URL in us-east-2."
  value       = aws_ecr_repository.secondary.repository_url
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB Global Table."
  value       = aws_dynamodb_table.items.name
}

output "dynamodb_table_arn" {
  description = "ARN of the DynamoDB Global Table in us-east-1."
  value       = aws_dynamodb_table.items.arn
}

output "route53_zone_id" {
  description = "Route 53 Hosted Zone ID."
  value       = aws_route53_zone.main.zone_id
}

output "route53_name_servers" {
  description = "Point your domain registrar's NS records to these 4 servers."
  value       = aws_route53_zone.main.name_servers
}

output "app_pod_identity_role_arn" {
  description = "IAM Role ARN used by the FastAPI pods via EKS Pod Identity."
  value       = aws_iam_role.app.arn
}
