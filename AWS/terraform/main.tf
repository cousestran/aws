# Main Terraform configuration for AWS Scalable Web Application

# VPC and Networking
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr           = var.vpc_cidr
  vpc_name           = "${var.project_name}-vpc"
  availability_zones = var.availability_zones

  public_subnet_cidrs    = var.public_subnet_cidrs
  private_app_subnet_cidrs = var.private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.private_db_subnet_cidrs

  enable_dns_hostnames = true
  enable_dns_support   = true
}

# Security Groups and IAM Roles
module "security" {
  source = "./modules/security"

  vpc_id      = module.vpc.vpc_id
  vpc_cidr    = module.vpc.vpc_cidr
  project_name = var.project_name
}

# RDS Database
module "database" {
  source = "./modules/database"

  vpc_id             = module.vpc.vpc_id
  db_subnet_group_id = module.vpc.db_subnet_group_id
  db_security_group_id = module.security.rds_security_group_id

  db_instance_class = var.db_instance_class
  db_allocated_storage = var.db_allocated_storage
  db_engine         = var.db_engine
  db_engine_version = var.db_engine_version
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  multi_az          = var.multi_az
  storage_type      = var.storage_type
  backup_retention_period = var.backup_retention_period

  project_name = var.project_name
  environment  = var.environment
}

# EC2 Launch Template and Auto Scaling
module "compute" {
  source = "./modules/compute"

  vpc_id             = module.vpc.vpc_id
  private_app_subnet_ids = module.vpc.private_app_subnet_ids
  ec2_security_group_id  = module.security.ec2_security_group_id
  iam_instance_profile_name = module.security.iam_instance_profile_name

  ami_id           = var.ami_id
  instance_type    = var.instance_type
  key_name         = var.key_name
  user_data_script = templatefile("${path.module}/../scripts/user-data.sh", {})

  asg_min_size     = var.asg_min_size
  asg_max_size     = var.asg_max_size
  asg_desired_size = var.asg_desired_size

  project_name = var.project_name
  environment  = var.environment
}

# Application Load Balancer
module "loadbalancer" {
  source = "./modules/loadbalancer"

  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id

  target_group_id    = module.compute.target_group_id

  certificate_arn    = var.certificate_arn

  project_name = var.project_name
  environment  = var.environment
}

# CloudFront Distribution
module "cdn" {
  source = "./modules/cdn"

  alb_dns_name = module.loadbalancer.alb_dns_name
  alb_zone_id  = module.loadbalancer.alb_zone_id

  domain_name = var.domain_name

  project_name = var.project_name
  environment  = var.environment
}

# WAF
module "waf" {
  source = "./modules/waf"

  cloudfront_distribution_id = module.cdn.cloudfront_distribution_id

  project_name = var.project_name
  environment  = var.environment
}

# Route 53 (optional)
module "dns" {
  source = "./modules/dns"

  domain_name = var.domain_name
  cloudfront_distribution_domain_name = module.cdn.cloudfront_distribution_domain_name
  cloudfront_distribution_hosted_zone_id = module.cdn.cloudfront_distribution_hosted_zone_id

  create_route53_records = var.create_route53_records

  project_name = var.project_name
  environment  = var.environment
}

# CloudWatch Monitoring and SNS Alerts
module "monitoring" {
  source = "./modules/monitoring"

  alb_arn_suffix    = module.loadbalancer.alb_arn_suffix
  rds_instance_id   = module.database.db_instance_id
  asg_name          = module.compute.asg_name

  sns_email_endpoint = var.sns_email_endpoint

  project_name = var.project_name
  environment  = var.environment
}
