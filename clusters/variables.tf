variable "project_name" {
  description = "Prefix used for naming regional EKS clusters."
  type        = string
  default     = "eks-failover"
}

variable "k8s_version" {
  description = "Kubernetes version in EKS standard support."
  type        = string
  default     = "1.35"
}

variable "gh_deploy_role_arn" {
  description = "IAM Role ARN for GitHub Actions deploy role (from bootstrap outputs)."
  type        = string
}

variable "app_pod_identity_role_arn" {
  description = "IAM Role ARN for FastAPI pods (from persistent outputs)."
  type        = string
}

variable "enable_secondary" {
  description = "Set to true in Phase 6 to provision the secondary us-east-2 cluster."
  type        = bool
  default     = false
}
