# Database Module - Creates RDS Multi-AZ database

resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-db"

  engine               = var.db_engine
  engine_version       = var.db_engine_version
  instance_class       = var.db_instance_class
  allocated_storage    = var.db_allocated_storage
  storage_type         = var.storage_type
  storage_encrypted    = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  multi_az                = var.multi_az
  db_subnet_group_name    = var.db_subnet_group_id
  vpc_security_group_ids  = [var.db_security_group_id]
  publicly_accessible     = false

  backup_retention_period = var.backup_retention_period
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  skip_final_snapshot    = false
  final_snapshot_identifier = "${var.project_name}-db-final-snapshot"

  performance_insights_enabled = true

  tags = {
    Name        = "${var.project_name}-db"
    Environment = var.environment
  }

  # Ensure DB is created before other resources depend on it
  lifecycle {
    create_before_destroy = true
  }
}

# DB Parameter Group (optional)
resource "aws_db_parameter_group" "main" {
  name   = "${var.project_name}-db-parameter-group"
  family = "${var.db_engine}${var.db_engine_version}"

  parameter {
    name  = "max_connections"
    value = "100"
  }

  tags = {
    Name        = "${var.project_name}-db-parameter-group"
    Environment = var.environment
  }
}

# Apply parameter group
resource "aws_db_instance_parameter_group_association" "main" {
  db_instance_identifier = aws_db_instance.main.id
  parameter_group_name   = aws_db_parameter_group.main.id
}
