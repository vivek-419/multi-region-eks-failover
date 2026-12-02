data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

# -----------------------------------------------------------------------------
# Route 53 Deep Health Checks (/health -> checks DynamoDB connectivity)
# -----------------------------------------------------------------------------
resource "aws_route53_health_check" "primary" {
  fqdn              = var.primary_alb_hostname
  port              = 80
  type              = "HTTP"
  resource_path     = "/health"
  failure_threshold = 2
  request_interval  = 30

  tags = {
    Name = "eks-failover-primary-us-east-1"
  }
}

resource "aws_route53_health_check" "secondary" {
  fqdn              = var.secondary_alb_hostname
  port              = 80
  type              = "HTTP"
  resource_path     = "/health"
  failure_threshold = 2
  request_interval  = 30

  tags = {
    Name = "eks-failover-secondary-us-east-2"
  }
}

# -----------------------------------------------------------------------------
# Active-Passive Failover Records (api.<domain_name>)
# -----------------------------------------------------------------------------
resource "aws_route53_record" "primary" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "${var.record_prefix}.${var.domain_name}"
  type    = "CNAME"
  ttl     = 30
  records = [var.primary_alb_hostname]

  set_identifier = "primary-us-east-1"
  failover_routing_policy {
    type = "PRIMARY"
  }
  health_check_id = aws_route53_health_check.primary.id
}

resource "aws_route53_record" "secondary" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "${var.record_prefix}.${var.domain_name}"
  type    = "CNAME"
  ttl     = 30
  records = [var.secondary_alb_hostname]

  set_identifier = "secondary-us-east-2"
  failover_routing_policy {
    type = "SECONDARY"
  }
  health_check_id = aws_route53_health_check.secondary.id
}
