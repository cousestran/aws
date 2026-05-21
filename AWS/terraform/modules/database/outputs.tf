output "db_instance_id" {
  description = "Database instance ID"
  value       = aws_db_instance.main.id
}

output "db_instance_endpoint" {
  description = "Database instance endpoint"
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "db_instance_address" {
  description = "Database instance address"
  value       = aws_db_instance.main.address
  sensitive   = true
}

output "db_instance_port" {
  description = "Database instance port"
  value       = aws_db_instance.main.port
}

output "db_instance_username" {
  description = "Database instance username"
  value       = aws_db_instance.main.username
  sensitive   = true
}
