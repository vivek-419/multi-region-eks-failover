variable "project_name" {
  description = "Prefix used for naming persistent resources."
  type        = string
  default     = "eks-failover"
}

variable "domain_name" {
  description = "Root domain name for the Route 53 hosted zone (e.g. 'yourdomain.click')."
  type        = string
}
