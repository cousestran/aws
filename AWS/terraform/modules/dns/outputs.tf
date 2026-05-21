output "route53_zone_id" {
  description = "Route 53 hosted zone ID"
  value       = var.create_route53_records ? aws_route53_zone.main[0].zone_id : data.aws_route53_zone.main[0].zone_id
}

output "route53_record_name" {
  description = "Route 53 record name"
  value       = var.domain_name != "" ? var.domain_name : "${var.project_name}.example.com"
}

output "health_check_id" {
  description = "Route 53 health check ID"
  value       = var.create_route53_records ? aws_route53_health_check.web_app[0].id : null
}
