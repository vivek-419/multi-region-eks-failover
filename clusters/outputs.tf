output "primary_cluster_name" {
  description = "Primary EKS cluster name (us-east-1)."
  value       = module.primary.cluster_name
}

output "primary_vpc_id" {
  description = "Primary VPC ID (us-east-1)."
  value       = module.primary.vpc_id
}

output "secondary_cluster_name" {
  description = "Secondary EKS cluster name (us-east-2), or null if disabled."
  value       = var.enable_secondary ? module.secondary[0].cluster_name : null
}

output "secondary_vpc_id" {
  description = "Secondary VPC ID (us-east-2), or null if disabled."
  value       = var.enable_secondary ? module.secondary[0].vpc_id : null
}
