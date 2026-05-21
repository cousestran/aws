# AWS Solutions Architect Associate

# Graduation Project

## Project 1: Scalable Web Application with ALB and Auto Scaling

---

# Project Overview

This project demonstrates the design and deployment of a highly available, scalable, secure, and production-grade web application architecture on AWS.

The solution uses EC2 instances deployed in private subnets across two Availability Zones inside a custom VPC. Incoming traffic is distributed through an Application Load Balancer (ALB), while Amazon CloudFront improves global content delivery performance. AWS WAF protects the application against common web attacks, and Amazon RDS Multi-AZ provides a resilient database backend with automatic failover.

The project follows AWS Well-Architected Framework principles including:

* High Availability
* Scalability
* Security
* Reliability
* Performance Efficiency
* Operational Excellence

---

# Solution Architecture Diagram

```mermaid
flowchart TB

    User[Users]

    User --> R53[Amazon Route 53]

    R53 --> CF[Amazon CloudFront]

    CF --> WAF[AWS WAF]

    WAF --> ALB[Application Load Balancer]

    subgraph AWS["AWS Cloud"]

        subgraph VPC["Amazon VPC"]

            subgraph PublicAZ1["Public Subnet AZ1"]
                NAT1[NAT Gateway AZ1]
            end

            subgraph PublicAZ2["Public Subnet AZ2"]
                NAT2[NAT Gateway AZ2]
            end

            subgraph PublicALB["Public ALB Subnets"]
                ALB
            end

            subgraph PrivateApp1["Private App Subnet AZ1"]
                EC2A[EC2 Instance AZ1]
            end

            subgraph PrivateApp2["Private App Subnet AZ2"]
                EC2B[EC2 Instance AZ2]
            end

            subgraph PrivateDB1["Private DB Subnet AZ1"]
                RDS1[(Primary RDS)]
            end

            subgraph PrivateDB2["Private DB Subnet AZ2"]
                RDS2[(Standby RDS)]
            end

            ASG[Auto Scaling Group]

            ASG --> EC2A
            ASG --> EC2B

            ALB --> EC2A
            ALB --> EC2B

            EC2A --> RDS1
            EC2B --> RDS1

            EC2A --> SSM[AWS Systems Manager]
            EC2B --> SSM

        end

    end

    CloudWatch[CloudWatch Monitoring]
    SNS[SNS Notifications]

    ASG --> CloudWatch
    ALB --> CloudWatch
    RDS1 --> CloudWatch

    CloudWatch --> SNS
```

---

# AWS Services Used

| AWS Service               | Purpose                            |
| ------------------------- | ---------------------------------- |
| Amazon VPC                | Network isolation and segmentation |
| Public Subnets            | Host ALB and NAT Gateways          |
| Private Subnets           | Host EC2 and RDS                   |
| Internet Gateway          | Internet connectivity              |
| NAT Gateway               | Secure outbound internet access    |
| EC2 Instances             | Host the web application           |
| Auto Scaling Group        | Automatic scaling                  |
| Launch Template           | EC2 configuration                  |
| Application Load Balancer | Traffic distribution               |
| AWS WAF                   | Web application firewall           |
| Amazon CloudFront         | Global CDN                         |
| Amazon RDS Multi-AZ       | Highly available database          |
| Route 53                  | DNS and routing                    |
| Systems Manager           | Secure server access               |
| CloudWatch                | Monitoring and logging             |
| SNS                       | Notifications and alerts           |

---

# Architecture Description

## 1. Networking Layer

A custom Amazon VPC is created with public and private subnets distributed across two Availability Zones.

### Public Subnets

Used for:

* Application Load Balancer
* NAT Gateways

### Private Application Subnets

Used for:

* EC2 application servers

### Private Database Subnets

Used for:

* Amazon RDS Multi-AZ database

---

# Internet Gateway

The Internet Gateway allows internet access to public resources such as the ALB.

---

# NAT Gateway

The NAT Gateway allows EC2 instances in private subnets to access the internet securely for updates and package downloads without exposing them publicly.

---

# 2. Compute Layer

## EC2 Instances

The web application runs on EC2 instances located inside private subnets.

### Example Configuration

| Setting       | Value                           |
| ------------- | ------------------------------- |
| AMI           | Amazon Linux 2023               |
| Instance Type | t3.micro                        |
| Web Server    | NGINX                           |
| Access Method | Systems Manager Session Manager |

---

# Launch Template

The Launch Template defines:

* AMI
* Instance type
* Security groups
* IAM role
* User data script

---

# Auto Scaling Group

The Auto Scaling Group automatically:

* Launches new EC2 instances during high traffic
* Terminates instances during low traffic

### Scaling Policy

* Target Tracking
* CPU Utilization: 60%

---

# 3. Load Balancing Layer

# Application Load Balancer (ALB)

The ALB distributes incoming traffic across healthy EC2 instances.

### Features

* Layer 7 routing
* Health checks
* HTTPS support
* Path-based routing

---

# Listener Rules

| Port | Action                          |
| ---- | ------------------------------- |
| 80   | Redirect HTTP to HTTPS          |
| 443  | Forward traffic to Target Group |

---

# 4. Security Layer

# AWS WAF

AWS WAF protects the application from:

* SQL Injection
* Cross-site scripting (XSS)
* OWASP Top 10 attacks
* Excessive requests
* Malicious bots

---

# Security Groups

## ALB Security Group

Allows:

* HTTP (80)
* HTTPS (443)

From:

* Internet

---

## EC2 Security Group

Allows:

* HTTP traffic only from ALB

Blocks:

* Direct public access

---

## RDS Security Group

Allows:

* Database traffic only from EC2 instances

---

# 5. Content Delivery Layer

# Amazon CloudFront

CloudFront acts as a global CDN to:

* Reduce latency
* Cache static assets
* Improve application performance

### Cached Content

* Images
* CSS
* JavaScript
* Static files

---

# 6. Database Layer

# Amazon RDS Multi-AZ

The application database uses:

* MySQL or PostgreSQL

### Features

* Multi-AZ deployment
* Automated failover
* Automated backups
* High availability

---

# Database Security

* Database deployed in private subnets
* No public access
* Encrypted storage
* Restricted Security Groups

---

# 7. DNS Layer

# Amazon Route 53

Route 53 is used for:

* Domain management
* DNS resolution
* Health checks

### Alias Record

Points the domain to:

* CloudFront or ALB

---

# 8. Monitoring and Alerting

# Amazon CloudWatch

CloudWatch monitors:

* EC2 CPU usage
* ALB request count
* Database connections
* Auto Scaling events

---

# Amazon SNS

SNS sends notifications for:

* High CPU usage
* Failed health checks
* Scaling events
* Infrastructure alerts

---

# 9. Secure Access Management

# AWS Systems Manager Session Manager

Used instead of SSH or Bastion Hosts.

### Benefits

* No public SSH access
* IAM-based authentication
* Audit logging
* Improved security

---

# Deployment Steps

## Step 1 — Create VPC

* Create VPC
* Create subnets
* Configure route tables

---

## Step 2 — Configure Networking

* Attach Internet Gateway
* Create NAT Gateways

---

## Step 3 — Configure Security

* Create Security Groups
* Configure IAM roles

---

## Step 4 — Deploy Database

* Create RDS Multi-AZ instance

---

## Step 5 — Create Launch Template

* Configure EC2 settings
* Add User Data script

---

## Step 6 — Configure Auto Scaling

* Create Auto Scaling Group
* Attach Target Group

---

## Step 7 — Configure ALB

* Create listeners
* Configure health checks

---

## Step 8 — Configure CloudFront

* Set ALB as origin

---

## Step 9 — Configure WAF

* Attach WAF to CloudFront or ALB

---

## Step 10 — Configure Route 53

* Create Alias record

---

## Step 11 — Configure Monitoring

* Create CloudWatch dashboards
* Configure SNS alerts

---

# Example User Data Script

```bash
#!/bin/bash

yum update -y

yum install -y nginx

systemctl enable nginx

systemctl start nginx

echo "<h1>Scalable AWS Web Application</h1>" > /usr/share/nginx/html/index.html
```

---

# Security Best Practices Implemented

* EC2 instances in private subnets
* No public SSH access
* WAF protection enabled
* IAM least privilege
* Encrypted database storage
* Multi-AZ deployment
* Security Group isolation
* Bastion-free management using Systems Manager

---

# High Availability Features

* Multi-AZ architecture
* Application Load Balancer
* Auto Scaling Group
* Health checks
* RDS failover
* CloudFront edge caching

---

# Scalability Features

* Horizontal scaling
* Target tracking policies
* Elastic infrastructure
* CDN caching

---

# Monitoring Features

* CloudWatch dashboards
* CloudWatch alarms
* SNS notifications
* Health monitoring

---

# Repository Structure

```text
aws-scalable-web-application/
│
├── README.md
│
├── architecture/
│   ├── architecture-diagram.png
│   └── architecture-diagram.drawio
│
├── screenshots/
│   ├── vpc.png
│   ├── alb.png
│   ├── asg.png
│   ├── rds.png
│   ├── waf.png
│   ├── cloudfront.png
│   └── cloudwatch.png
│
├── scripts/
│   └── user-data.sh
│
├── docs/
│   ├── deployment-guide.md
│   ├── security-design.md
│   ├── monitoring.md
│   └── troubleshooting.md
│
└── demo/
    └── demo-video-link.txt
```

---

# Screenshots to Include

* VPC Configuration
* Subnets
* Route Tables
* ALB
* Auto Scaling Group
* EC2 Instances
* RDS
* WAF
* CloudFront
* Route 53
* CloudWatch Dashboard
* SNS Alerts

---

# Optional Demo Deliverable

## Live URL

```text
https://yourdomain.com
```

---

## Demo Video

```text
https://your-video-link.com
```

---

# Learning Outcomes

Through this project, the following AWS concepts were learned and implemented:

* Designing secure VPC architectures
* Deploying highly available applications
* Configuring Application Load Balancers
* Implementing Auto Scaling
* Using CloudFront for global caching
* Securing applications using AWS WAF
* Managing EC2 instances using Systems Manager
* Monitoring infrastructure using CloudWatch
* Implementing Multi-AZ database deployments

---

# Future Improvements

Possible future enhancements include:

* CI/CD pipeline using CodePipeline
* Infrastructure as Code using Terraform
* Containerization using ECS or EKS
* Redis caching using ElastiCache
* AWS Shield Advanced
* Centralized logging using OpenSearch

---

# Conclusion

This project demonstrates a production-grade AWS architecture designed using AWS best practices. The solution provides scalability, high availability, security, and operational efficiency suitable for enterprise-level workloads and modern cloud-native applications.
