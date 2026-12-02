variable "region_name" {
  description = "AWS region name for this cluster (e.g. us-east-1)."
  type        = string
}

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the regional VPC (e.g. 10.10.0.0/16)."
  type        = string
}

variable "k8s_version" {
  description = "Kubernetes version in EKS standard support (e.g. 1.32)."
  type        = string
}

variable "gh_deploy_role_arn" {
  description = "IAM Role ARN for GitHub Actions deploy role (granted cluster-admin access)."
  type        = string
}

variable "app_pod_identity_role_arn" {
  description = "IAM Role ARN for the FastAPI application pods (from persistent outputs)."
  type        = string
}
