output "state_bucket_name" {
  description = "S3 bucket name for Terraform remote state."
  value       = aws_s3_bucket.tfstate.bucket
}

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC identity provider."
  value       = aws_iam_openid_connect_provider.github.arn
}

output "gh_plan_role_arn" {
  description = "IAM Role ARN for GitHub Actions PR plan/validation jobs."
  value       = aws_iam_role.gh_plan.arn
}

output "gh_deploy_role_arn" {
  description = "IAM Role ARN for GitHub Actions main-branch deployments."
  value       = aws_iam_role.gh_deploy.arn
}
