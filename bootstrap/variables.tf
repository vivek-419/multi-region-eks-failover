variable "aws_region" {
  description = "Primary AWS region for bootstrap resources and Terraform state."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used for naming project resources."
  type        = string
  default     = "eks-failover"
}

variable "github_repo" {
  description = "GitHub repository in 'owner/repo' format for OIDC trust policies."
  type        = string

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repo))
    error_message = "github_repo must be in 'owner/repo' format (e.g. 'vivek-4199/multi-region-eks-failover')."
  }
}
