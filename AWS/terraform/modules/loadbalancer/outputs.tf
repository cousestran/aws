output "alb_id" {
  description = "ALB ID"
  value       = aws_lb.web_app.id
}

output "alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.web_app.arn
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix"
  value       = aws_lb.web_app.arn_suffix
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.web_app.dns_name
}

output "alb_zone_id" {
  description = "ALB zone ID"
  value       = aws_lb.web_app.zone_id
}

output "alb_http_listener_arn" {
  description = "ALB HTTP listener ARN"
  value       = aws_lb_listener.http.arn
}

output "alb_https_listener_arn" {
  description = "ALB HTTPS listener ARN"
  value       = aws_lb_listener.https.arn
}
