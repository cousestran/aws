# Security Design

This document outlines the security architecture and best practices implemented in the AWS Scalable Web Application.

## Security Overview

The security design follows the AWS Well-Architected Framework Security Pillar, implementing defense-in-depth principles across multiple layers.

## Security Layers

### 1. Network Security

#### VPC Isolation
- Custom VPC with private IP addressing
- Network segmentation using subnets
- Multi-AZ deployment for high availability

#### Public vs Private Subnets
- **Public Subnets**: ALB and NAT Gateways only
- **Private Application Subnets**: EC2 instances (no direct internet access)
- **Private Database Subnets**: RDS instances (no direct internet access)

#### Internet Gateway
- Single IGW for VPC
- Controlled internet access through route tables
- No direct internet access to private resources

#### NAT Gateways
- One NAT Gateway per AZ
- Secure outbound internet access for private instances
- No inbound internet access to private resources

### 2. Compute Security

#### EC2 Instance Security
- Instances deployed in private subnets
- No public IP addresses
- No SSH access (Bastion-free architecture)
- Systems Manager Session Manager for access

#### IAM Roles
- Instance role with least privilege
- `AmazonSSMManagedInstanceCore` for Session Manager
- `CloudWatchAgentServerPolicy` for monitoring
- No long-term access keys on instances

#### Security Groups
- **EC2 Security Group**:
  - Inbound: HTTP/HTTPS only from ALB
  - Outbound: All traffic (for updates)
  - No direct SSH access
  - No direct internet access

### 3. Load Balancer Security

#### ALB Security Group
- **ALB Security Group**:
  - Inbound: HTTP (80) and HTTPS (443) from internet
  - Outbound: HTTP/HTTPS to EC2 instances
  - Layer 7 security features

#### SSL/TLS Termination
- HTTPS termination at ALB
- ACM certificate management
- SSL/TLS best practices
- HTTP to HTTPS redirect

#### Health Checks
- Regular health checks on target instances
- Automatic removal of unhealthy instances
- Prevents traffic to compromised instances

### 4. Web Application Firewall

#### AWS WAF Protection
- **AWS Managed Rules**:
  - Common Rule Set (general protection)
  - Known Bad Inputs Rule Set
  - SQL Injection Rule Set
  - Linux Rule Set

- **Custom Rules** (optional):
  - Rate limiting
  - Geo-blocking
  - IP whitelist/blacklist
  - Specific attack patterns

#### WAF Placement
- WAF attached to CloudFront distribution
- Protects against OWASP Top 10 attacks
- Blocks malicious traffic before reaching ALB

### 5. Database Security

#### RDS Security
- **Network Security**:
  - Database in private subnets
  - No public access
  - Security group restricted to EC2 instances only

- **Authentication**:
  - Strong master password
  - IAM database authentication (optional)
  - No direct root access

- **Encryption**:
  - At-rest encryption enabled
  - In-flight encryption (SSL/TLS)
  - AWS KMS for encryption keys

- **Backup Security**:
  - Automated backups encrypted
  - Point-in-time recovery
  - Manual snapshots encrypted

#### Multi-AZ Security
- Synchronous replication
- Automatic failover
- Data durability
- No single point of failure

### 6. Content Delivery Security

#### CloudFront Security
- **Origin Access**:
  - Origin access control (optional)
  - Signed URLs/cookies (optional)
  - HTTPS between CloudFront and origin

- **Edge Security**:
  - TLS 1.2+ at edge locations
  - HTTP/3 support
  - DDoS protection (AWS Shield)

- **Cache Security**:
  - No sensitive data in cache
  - Cache key configuration
  - Cache invalidation policies

### 7. DNS Security

#### Route 53 Security
- **DNSSEC** (optional)
- **Alias records** for AWS resources
- **Health checks** for failover
- **Private hosted zones** (optional)

### 8. Access Management

#### IAM Best Practices
- **Least Privilege**:
  - Granular permissions
  - Role-based access control
  - No service-wide permissions

- **Multi-Factor Authentication**:
  - MFA enabled for root account
  - MFA for IAM users
  - MFA for privileged operations

- **Access Keys**:
  - No long-term access keys
  - Temporary credentials via STS
  - Rotate keys regularly

- **Account Protection**:
  - Strong password policy
  - IAM user separation
  - Account alias

#### Systems Manager Security
- **Session Manager**:
  - No SSH keys required
  - IAM-based authentication
  - Audit logging
  - Session recording (optional)

- **Patch Management**:
  - Automated patching
  - Compliance reporting
  - Patch baselines

### 9. Monitoring and Logging

#### CloudWatch Security
- **Metric Filters**:
  - Security-related metrics
  - Anomaly detection
  - Custom metrics

- **Logs**:
  - VPC Flow Logs
  - CloudTrail logs
  - Application logs
  - Access logs

#### CloudTrail
- API activity logging
- Log file encryption
- Log delivery to S3
- Cross-region logging

#### SNS Security
- Encrypted topics
- Subscription authentication
- Access controls

### 10. Data Protection

#### Encryption Strategy
- **At Rest**:
  - EBS encryption
  - RDS encryption
  - S3 encryption (if used)
  - KMS management

- **In Transit**:
  - TLS 1.2+ everywhere
  - Certificate validation
  - Perfect forward secrecy

#### Data Classification
- Public data: Cached in CloudFront
- Private data: Encrypted in transit and at rest
- Sensitive data: Additional controls

### 11. Compliance Considerations

#### AWS Well-Architected Framework
- Security Pillar compliance
- Best practices implementation
- Regular reviews

#### Industry Standards
- OWASP Top 10 protection
- CIS benchmarks (optional)
- SOC 2 controls (optional)

### 12. Incident Response

#### Security Incident Process
1. Detection via CloudWatch alarms
2. Notification via SNS
3. Investigation using logs
4. Containment if needed
5. Recovery and remediation

#### Automated Response
- Auto Scaling for DDoS
- WAF rule updates
- Instance termination
- Security group modifications

## Security Checklist

### Network Security
- [x] VPC with private subnets
- [x] Security groups restrict access
- [x] NAT Gateways for outbound access
- [x] No direct internet access to private resources

### Compute Security
- [x] EC2 instances in private subnets
- [x] No SSH access
- [x] IAM roles with least privilege
- [x] Systems Manager for management

### Application Security
- [x] WAF protection enabled
- [x] HTTPS enforcement
- [x] Security headers
- [x] Input validation

### Data Security
- [x] Encryption at rest
- [x] Encryption in transit
- [x] Strong authentication
- [x] Backup encryption

### Access Control
- [x] MFA enabled
- [x] Least privilege IAM
- [x] No long-term access keys
- [x] Regular access reviews

### Monitoring
- [x] CloudWatch alarms
- [x] CloudTrail logging
- [x] VPC Flow Logs
- [x] SNS notifications

## Security Recommendations

### Immediate Improvements
1. Enable AWS Shield Standard (included)
2. Implement AWS Config rules
3. Enable GuardDuty for threat detection
4. Set up Security Hub

### Future Enhancements
1. AWS Shield Advanced for DDoS protection
2. Macie for data discovery
3. Secrets Manager for credential management
4. AWS Certificate Manager for certificate automation
5. PrivateLink for private connectivity
6. AWS WAF Bot Control

### Regular Security Tasks
1. Review CloudTrail logs daily
2. Rotate IAM access keys quarterly
3. Update WAF rules monthly
4. Review security groups monthly
5. Conduct penetration testing annually
6. Update incident response plan quarterly

## Security Contacts

- Security Team: security@example.com
- Incident Response: security@example.com
- AWS Support: AWS Console Support Center

## References

- AWS Security Best Practices: https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/welcome.html
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- AWS WAF: https://docs.aws.amazon.com/waf/
- AWS Shield: https://docs.aws.amazon.com/shield/
