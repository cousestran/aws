# Deployment Guide

This guide provides step-by-step instructions for deploying the AWS Scalable Web Application.

## Prerequisites

- AWS account with appropriate permissions
- AWS CLI installed and configured
- Basic understanding of AWS services
- Domain name (optional, for Route 53 configuration)

## Deployment Overview

The deployment follows this sequence:
1. VPC and Networking
2. Security Components
3. Database Layer
4. Compute Layer
5. Load Balancing
6. Content Delivery
7. DNS Configuration
8. Monitoring Setup

## Step 1: Create VPC

### 1.1 Create VPC
1. Navigate to VPC Dashboard in AWS Console
2. Click "Create VPC"
3. Configure:
   - Name tag: `scalable-web-app-vpc`
   - IPv4 CIDR block: `10.0.0.0/16`
   - IPv6 CIDR block: No IPv6 CIDR block
   - Tenancy: Default

### 1.2 Create Subnets

#### Public Subnets
- **Public Subnet AZ1**: `10.0.1.0/24` in us-east-1a
- **Public Subnet AZ2**: `10.0.2.0/24` in us-east-1b

#### Private Application Subnets
- **Private App Subnet AZ1**: `10.0.10.0/24` in us-east-1a
- **Private App Subnet AZ2**: `10.0.11.0/24` in us-east-1b

#### Private Database Subnets
- **Private DB Subnet AZ1**: `10.0.20.0/24` in us-east-1a
- **Private DB Subnet AZ2**: `10.0.21.0/24` in us-east-1b

### 1.3 Configure Route Tables

#### Public Route Table
1. Create route table: `public-route-table`
2. Add route: `0.0.0.0/0` → Internet Gateway
3. Associate with public subnets

#### Private Route Tables
1. Create route table: `private-route-table`
2. Add route: `0.0.0.0/0` → NAT Gateway
3. Associate with private application and database subnets

## Step 2: Configure Networking

### 2.1 Create Internet Gateway
1. Navigate to Internet Gateways
2. Create IGW: `scalable-web-app-igw`
3. Attach to VPC

### 2.2 Create NAT Gateways
1. Allocate Elastic IP for each NAT Gateway
2. Create NAT Gateway in each public subnet
3. Update private route tables to use NAT Gateways

## Step 3: Configure Security

### 3.1 Create Security Groups

#### ALB Security Group
- Name: `alb-security-group`
- Inbound Rules:
  - HTTP (80) from 0.0.0.0/0
  - HTTPS (443) from 0.0.0.0/0
- Outbound Rules:
  - All traffic to 0.0.0.0/0

#### EC2 Security Group
- Name: `ec2-security-group`
- Inbound Rules:
  - HTTP (80) from ALB security group
  - HTTPS (443) from ALB security group
- Outbound Rules:
  - All traffic to 0.0.0.0/0

#### RDS Security Group
- Name: `rds-security-group`
- Inbound Rules:
  - MySQL (3306) from EC2 security group
  - PostgreSQL (5432) from EC2 security group
- Outbound Rules:
  - No outbound rules

### 3.2 Create IAM Roles

#### EC2 Instance Role
1. Navigate to IAM → Roles
2. Create role: `ec2-instance-role`
3. Attach policies:
   - `AmazonSSMManagedInstanceCore`
   - `CloudWatchAgentServerPolicy`

## Step 4: Deploy Database

### 4.1 Create DB Subnet Group
1. Navigate to RDS → Subnet groups
2. Create: `db-subnet-group`
3. Select private database subnets

### 4.2 Create RDS Instance
1. Navigate to RDS → Databases
2. Create database:
   - Engine: MySQL or PostgreSQL
   - Template: Free tier or Production
   - DB instance identifier: `scalable-web-app-db`
   - Master username/password: Set secure credentials
   - DB instance class: `db.t3.micro`
   - Multi-AZ deployment: Yes
   - Storage type: General Purpose SSD
   - Allocated storage: 20 GB
   - VPC: Select your VPC
   - DB subnet group: `db-subnet-group`
   - Public access: No
   - Security group: `rds-security-group`
   - Backup retention: 7 days

## Step 5: Create Launch Template

### 5.1 Create Launch Template
1. Navigate to EC2 → Launch Templates
2. Create template: `web-app-launch-template`
3. Configure:
   - AMI: Amazon Linux 2023
   - Instance type: `t3.micro`
   - Key pair: (Optional, if using SSH)
   - Network: Private application subnets
   - Security group: `ec2-security-group`
   - IAM instance profile: `ec2-instance-role`

### 5.2 Add User Data
1. Expand Advanced details
2. Copy content from `scripts/user-data.sh`
3. Paste into User data field

## Step 6: Configure Auto Scaling

### 6.1 Create Target Group
1. Navigate to EC2 → Target Groups
2. Create target group: `web-app-target-group`
3. Protocol: HTTP
4. Port: 80
5. Health check path: `/`
6. Target type: Instance

### 6.2 Create Auto Scaling Group
1. Navigate to EC2 → Auto Scaling Groups
2. Create ASG: `web-app-asg`
3. Configure:
   - Launch template: `web-app-launch-template`
   - Network: Private application subnets
   - Group size: 2 (minimum), 4 (maximum), 2 (desired)
   - Target group: `web-app-target-group`

### 6.3 Configure Scaling Policy
1. Add scaling policy: Target tracking
2. Metric: Average CPU utilization
3. Target value: 60%
4. Instance warmup: 300 seconds

## Step 7: Configure ALB

### 7.1 Create Load Balancer
1. Navigate to EC2 → Load Balancers
2. Create ALB: `web-app-alb`
3. Scheme: Internet-facing
4. IP address type: IPv4
5. Network: Public ALB subnets
6. Security group: `alb-security-group`

### 7.2 Configure Listeners
1. Add listener on port 80:
   - Action: Redirect to HTTPS (443)
2. Add listener on port 443:
   - Action: Forward to target group
   - SSL certificate: Upload or select ACM certificate

### 7.3 Configure Health Checks
1. Target group health check settings:
   - Health check path: `/`
   - Interval: 30 seconds
   - Timeout: 5 seconds
   - Healthy threshold: 3
   - Unhealthy threshold: 2

## Step 8: Configure CloudFront

### 8.1 Create Distribution
1. Navigate to CloudFront
2. Create distribution
3. Origin settings:
   - Origin domain name: ALB DNS name
   - Origin protocol policy: HTTP Only
4. Default cache behavior:
   - Viewer protocol policy: Redirect HTTP to HTTPS
   - Allowed HTTP methods: GET, HEAD, OPTIONS
5. Settings:
   - Price class: Use only US and Europe
   - Alternate domain names: (Optional, your domain)

## Step 9: Configure WAF

### 9.1 Create Web ACL
1. Navigate to WAF
2. Create web ACL: `web-app-waf`
3. Add AWS managed rules:
   - AWSManagedRulesCommonRuleSet
   - AWSManagedRulesKnownBadInputsRuleSet
   - AWSManagedRulesSQLiRuleSet
   - AWSManagedRulesLinuxRuleSet

### 9.2 Associate WAF
1. Associate WAF with CloudFront distribution
2. Configure default action: Allow

## Step 10: Configure Route 53

### 10.1 Create Hosted Zone
1. Navigate to Route 53
2. Create hosted zone for your domain

### 10.2 Create Alias Record
1. Create record: `yourdomain.com`
2. Record type: A - Alias
3. Alias target: CloudFront distribution
4. Routing policy: Simple

## Step 11: Configure Monitoring

### 11.1 Create CloudWatch Dashboard
1. Navigate to CloudWatch → Dashboards
2. Create dashboard: `web-app-dashboard`
3. Add widgets for:
   - EC2 CPU utilization
   - ALB request count
   - ALB target response time
   - RDS database connections
   - RDS CPU utilization
   - Auto Scaling group size

### 11.2 Create CloudWatch Alarms
1. EC2 High CPU: >80% for 5 minutes
2. ALB 5XX errors: >5% for 5 minutes
3. RDS High CPU: >80% for 5 minutes
4. RDS Low storage: <20% remaining

### 11.3 Configure SNS
1. Create SNS topic: `web-app-alerts`
2. Subscribe email address
3. Attach CloudWatch alarms to SNS topic

## Verification

### Test the Deployment
1. Access the application via CloudFront URL
2. Verify load balancing by accessing multiple times
3. Check Auto Scaling by terminating an instance
4. Test WAF protection with security headers
5. Verify database connectivity
6. Check CloudWatch metrics

## Cleanup

To remove all resources:
1. Delete Auto Scaling Group
2. Delete Launch Template
3. Delete RDS instance
4. Delete Load Balancer
5. Delete CloudFront distribution
6. Delete WAF web ACL
7. Delete Route 53 records
8. Delete NAT Gateways
9. Delete Internet Gateway
10. Delete VPC and subnets
11. Delete Security Groups
12. Delete IAM roles

## Troubleshooting

See `troubleshooting.md` for common issues and solutions.
