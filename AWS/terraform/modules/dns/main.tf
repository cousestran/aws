# DNS Module - Creates Route 53 hosted zone and records

# Route 53 Hosted Zone (if creating new zone)
resource "aws_route53_zone" "main" {
  name = var.domain_name

  tags = {
    Name        = "${var.project_name}-hosted-zone"
    Environment = var.environment
  }

  count = var.create_route53_records && var.domain_name != "" ? 1 : 0
}

# Alias record for CloudFront
resource "aws_route53_record" "cloudfront_alias" {
  zone_id = var.create_route53_records ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.main[0].zone_id
  name    = var.domain_name != "" ? var.domain_name : "${var.project_name}.example.com"
  type    = "A"

  alias {
    name                   = var.cloudfront_distribution_domain_name
    zone_id                = var.cloudfront_distribution_hosted_zone_id
    evaluate_target_health = true
  }

  count = var.create_route53_records ? 1 : 0
}

# Data source to lookup existing hosted zone
data "aws_route53_zone" "main" {
  name = var.domain_name

  count = var.create_route53_records && var.domain_name != "" ? 0 : 1
}

# Health check for the application
resource "aws_route53_health_check" "web_app" {
  fqdn              = var.cloudfront_distribution_domain_name
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3

  count = var.create_route53_records ? 1 : 0

  tags = {
    Name        = "${var.project_name}-health-check"
    Environment = var.environment
  }
}
