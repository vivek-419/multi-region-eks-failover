output "api_fqdn" {
  description = "Failover API domain name."
  value       = aws_route53_record.primary.fqdn
}

output "primary_health_check_id" {
  description = "Route 53 Health Check ID for us-east-1."
  value       = aws_route53_health_check.primary.id
}

output "secondary_health_check_id" {
  description = "Route 53 Health Check ID for us-east-2."
  value       = aws_route53_health_check.secondary.id
}
