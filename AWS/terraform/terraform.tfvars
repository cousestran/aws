# AWS Scalable Web Application - Terraform Variables
# Copy this file to terraform.tfvars and update with your values

# AWS Configuration
aws_region  = "us-east-1"
project_name = "scalable-web-app"
environment  = "prod"

# Networking
vpc_cidr                 = "10.0.0.0/16"
availability_zones        = ["us-east-1a", "us-east-1b"]
public_subnet_cidrs       = ["10.0.1.0/24", "10.0.2.0/24"]
private_app_subnet_cidrs  = ["10.0.10.0/24", "10.0.11.0/24"]
private_db_subnet_cidrs   = ["10.0.20.0/24", "10.0.21.0/24"]

# EC2 Configuration
ami_id        = "ami-0c7217cdde317cfec" # Update with latest Amazon Linux 2023 AMI
instance_type = "t3.micro"
key_name      = "" # Leave empty if using Session Manager

# Auto Scaling
asg_min_size     = 2
asg_max_size     = 4
asg_desired_size = 2

# Database Configuration
db_engine            = "mysql"
db_engine_version    = "8.0"
db_instance_class     = "db.t3.micro"
db_allocated_storage  = 20
db_name               = "webappdb"
db_username           = "admin"
db_password           = "YourSecurePassword123!" # Change this!
multi_az              = true
storage_type          = "gp2"
backup_retention_period = 7

# SSL Certificate
certificate_arn = "" # Provide ACM certificate ARN if you have one

# Domain Configuration
domain_name            = "yourdomain.com" # Leave empty if not using custom domain
create_route53_records = false # Set to true if you want Route 53 records

# Monitoring
sns_email_endpoint = "your-email@example.com" # Email for alerts
