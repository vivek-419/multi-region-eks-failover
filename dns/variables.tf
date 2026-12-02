variable "domain_name" {
  description = "Root domain name for the Route 53 hosted zone (must match persistent/)."
  type        = string
}

variable "record_prefix" {
  description = "Subdomain prefix for the API endpoint."
  type        = string
  default     = "api"
}

variable "primary_alb_hostname" {
  description = "ALB DNS hostname for the primary us-east-1 cluster."
  type        = string
}

variable "secondary_alb_hostname" {
  description = "ALB DNS hostname for the secondary us-east-2 cluster."
  type        = string
}
