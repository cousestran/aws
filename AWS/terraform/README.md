# Terraform Deployment Guide

This guide explains how to deploy the AWS Scalable Web Application using Terraform.

## Prerequisites

- Terraform >= 1.0 installed
- AWS CLI installed and configured
- AWS account with appropriate permissions
- Basic understanding of Terraform and AWS

## Quick Start

### 1. Install Terraform

```bash
# macOS
brew install terraform

# Linux
wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
unzip terraform_1.5.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Windows
# Download from https://www.terraform.io/downloads.html
```

### 2. Configure AWS Credentials

```bash
aws configure
```

### 3. Initialize Terraform

```bash
cd terraform
terraform init
```

### 4. Configure Variables

Copy the example variables file and customize:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:
- Update AMI ID for your region
- Set secure database password
- Configure domain name (optional)
- Set email endpoint for alerts

### 5. Plan Deployment

```bash
terraform plan -out=tfplan
```

Review the plan to see what resources will be created.

### 6. Deploy Infrastructure

```bash
terraform apply tfplan
```

Type `yes` when prompted to confirm.

### 7. Get Outputs

After deployment, view important outputs:

```bash
terraform output
```

## Detailed Configuration

### Required Variables

You must provide these variables in `terraform.tfvars`:

```hcl
# Database password (REQUIRED)
db_password = "YourSecurePassword123!"

# AMI ID for your region (REQUIRED)
ami_id = "ami-0c7217cdde317cfec"
```

### Finding the Latest AMI ID

```bash
# For Amazon Linux 2023 in us-east-1
aws ec2 describe-images \
  --owners amazon \
  --filters "Name=name,Values=al2023-ami-2023.*-x86_64" \
  --query "sort_by(Images, &CreationDate)[-1].ImageId" \
  --output text
```

### ACM Certificate Setup

#### Option 1: Use existing certificate
```hcl
certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/abcdef123456"
```

#### Option 2: Let Terraform create certificate
```hcl
certificate_arn = "" # Leave empty
# Terraform will create and validate certificate automatically
```

### Domain Configuration

#### Without custom domain
```hcl
domain_name = ""
create_route53_records = false
```

#### With custom domain
```hcl
domain_name = "example.com"
create_route53_records = true
```

## Module Structure

```
terraform/
├── main.tf              # Main configuration
├── variables.tf         # Input variables
├── outputs.tf          # Output values
├── provider.tf         # AWS provider
├── versions.tf         # Terraform version constraints
├── terraform.tfvars    # Your variable values
├── terraform.tfstate   # State file (created after init)
└── modules/
    ├── vpc/           # VPC, subnets, networking
    ├── security/      # Security groups, IAM roles
    ├── database/      # RDS database
    ├── compute/       # EC2, Auto Scaling
    ├── loadbalancer/  # Application Load Balancer
    ├── cdn/           # CloudFront distribution
    ├── waf/           # WAF web ACL
    ├── dns/           # Route 53 (optional)
    └── monitoring/    # CloudWatch, SNS
```

## Common Commands

### Planning
```bash
terraform plan                    # Preview changes
terraform plan -out=tfplan        # Save plan for apply
terraform plan -destroy           # Preview destroy
```

### Deployment
```bash
terraform apply                   # Interactive apply
terraform apply tfplan           # Apply saved plan
terraform apply -auto-approve     # Non-interactive apply
```

### Management
```bash
terraform refresh                 # Refresh state
terraform show                    # Show current state
terraform output                  # Show outputs
terraform output alb_dns_name     # Show specific output
```

### Destruction
```bash
terraform destroy                 # Destroy all resources
terraform destroy -auto-approve   # Non-interactive destroy
```

### State Management
```bash
terraform state list              # List resources in state
terraform state show <resource>   # Show resource details
terraform state mv <src> <dst>    # Move resource in state
terraform taint <resource>        # Mark resource for recreation
terraform untaint <resource>      # Remove taint
```

## Cost Estimation

Before deploying, estimate costs:

```bash
# Install terraform-infracost (optional)
brew install infracost

# Estimate costs
infracost breakdown --path .
```

### Monthly Cost Estimate (Free Tier Eligible)

- EC2 instances (2x t3.micro): ~$15/month (if not free tier)
- RDS (db.t3.micro): ~$15/month (if not free tier)
- NAT Gateways (2x): ~$32/month + data transfer
- ALB: ~$0.025/hour + LCU charges
- CloudFront: Pay-as-you-go + data transfer
- WAF: $5/web ACL + rule group fees
- Route 53: $0.50/hosted zone + per-query fees

**Note:** NAT Gateways are the most expensive component. Consider using a single NAT Gateway for cost savings.

## Troubleshooting

### Common Issues

#### 1. AMI Not Found
```
Error: error launching source instance: InvalidAMIID.NotFound
```
**Solution:** Update `ami_id` variable with valid AMI for your region.

#### 2. Database Password Too Weak
```
Error: Password validation failed
```
**Solution:** Use a strong password with uppercase, lowercase, numbers, and special characters.

#### 3. Certificate Validation Timeout
```
Error: Certificate validation timed out
```
**Solution:** Manually add DNS validation records to your domain registrar.

#### 4. Resource Limits Exceeded
```
Error: QuotaExceededException
```
**Solution:** Request service quota increase or use smaller instance types.

#### 5. NAT Gateway Creation Fails
```
Error: Insufficient capacity
```
**Solution:** Try different availability zones or region.

### Debugging

```bash
# Enable debug logging
export TF_LOG=DEBUG
terraform apply

# Detailed error messages
terraform apply -detailed-exitcode

# Keep state on failure
terraform apply -lock=false
```

## Security Best Practices

1. **Never commit terraform.tfvars** - It contains sensitive data
2. **Use remote state** - Store state in S3 with encryption
3. **Enable MFA** - Require MFA for AWS account
4. **Rotate credentials** - Regularly rotate database passwords
5. **Use IAM roles** - Instead of access keys
6. **Enable encryption** - All resources encrypted by default
7. **Review security groups** - Restrict access as needed

## Remote State (Recommended)

For team collaboration, use remote state:

### Backend Configuration

```hcl
terraform {
  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "scalable-web-app/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}
```

### Create State Bucket

```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket my-terraform-state \
  --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

## Workspaces

Use Terraform workspaces for multiple environments:

```bash
# Create workspace
terraform workspace new dev

# List workspaces
terraform workspace list

# Switch workspace
terraform workspace switch prod

# Set different variables per workspace
terraform apply -var-file="dev.tfvars"
```

## Validation

Validate configuration before applying:

```bash
terraform fmt -check
terraform validate
terraform plan -detailed-exitcode
```

## Upgrades

Upgrading Terraform versions:

```bash
# Check version constraints
terraform version

# Upgrade
terraform init -upgrade
```

## Cleanup

To remove all resources:

```bash
terraform destroy
```

**Important:** Resources are destroyed in dependency order. Some resources may fail to delete if they have dependencies.

## Support

- AWS Documentation: https://docs.aws.amazon.com/
- Terraform Documentation: https://www.terraform.io/docs
- Troubleshooting: See `../docs/troubleshooting.md`
- Deployment Guide: See `../docs/deployment-guide.md`

## Next Steps

1. **Verify Deployment**: Check CloudWatch dashboard
2. **Test Application**: Access via CloudFront URL
3. **Configure DNS**: Set up Route 53 records
4. **Monitor Alerts**: Check SNS notifications
5. **Document**: Update project documentation

## Important Notes

- **NAT Gateway Cost**: ~$32/month per NAT Gateway
- **Database Storage**: Monitor and expand as needed
- **Security Groups**: Review regularly
- **Backups**: RDS automated backups enabled
- **SSL Certificates**: ACM certificates auto-renew
- **Scaling**: Auto Scaling configured for CPU-based scaling
