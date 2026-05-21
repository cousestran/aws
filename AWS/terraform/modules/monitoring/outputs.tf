output "sns_topic_arn" {
  description = "SNS topic ARN for alerts"
  value       = aws_sns_topic.alerts.arn
}

output "cloudwatch_dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = "https://${data.aws_region.current.name}.console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.name}#dashboards:name=${aws_cloudwatch_dashboard.web_app.dashboard_name}"
}

output "alarm_arns" {
  description = "CloudWatch alarm ARNs"
  value = {
    ec2_high_cpu    = aws_cloudwatch_metric_alarm.ec2_high_cpu.arn
    alb_high_errors = aws_cloudwatch_metric_alarm.alb_high_errors.arn
    rds_high_cpu    = aws_cloudwatch_metric_alarm.rds_high_cpu.arn
    rds_low_storage = aws_cloudwatch_metric_alarm.rds_low_storage.arn
  }
}
