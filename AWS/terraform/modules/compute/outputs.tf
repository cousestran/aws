output "launch_template_id" {
  description = "Launch template ID"
  value       = aws_launch_template.web_app.id
}

output "target_group_id" {
  description = "Target group ID"
  value       = aws_lb_target_group.web_app.id
}

output "target_group_arn" {
  description = "Target group ARN"
  value       = aws_lb_target_group.web_app.arn
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = aws_autoscaling_group.web_app.name
}

output "asg_arn" {
  description = "Auto Scaling Group ARN"
  value       = aws_autoscaling_group.web_app.arn
}

output "ec2_instance_ids" {
  description = "EC2 instance IDs in the ASG"
  value       = aws_autoscaling_group.web_app.instances
}
