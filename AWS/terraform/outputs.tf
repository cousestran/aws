output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs"
  value       = module.vpc.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Private database subnet IDs"
  value       = module.vpc.private_db_subnet_ids
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.loadbalancer.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB zone ID"
  value       = module.loadbalancer.alb_zone_id
}

output "cloudfront_distribution_domain_name" {
  description = "CloudFront distribution domain name"
  value       = module.cdn.cloudfront_distribution_domain_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = module.cdn.cloudfront_distribution_id
}

output "db_instance_endpoint" {
  description = "Database instance endpoint"
  value       = module.database.db_instance_endpoint
  sensitive   = true
}

output "db_instance_id" {
  description = "Database instance ID"
  value       = module.database.db_instance_id
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.compute.asg_name
}

output "ec2_instance_ids" {
  description = "EC2 instance IDs"
  value       = module.compute.ec2_instance_ids
}

output "security_group_ids" {
  description = "Security group IDs"
  value = {
    alb = module.security.alb_security_group_id
    ec2 = module.security.ec2_security_group_id
    rds = module.security.rds_security_group_id
  }
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alerts"
  value       = module.monitoring.sns_topic_arn
}

output "cloudwatch_dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = module.monitoring.cloudwatch_dashboard_url
}
