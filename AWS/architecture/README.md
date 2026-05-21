# Architecture Diagrams

This directory contains architecture diagrams for the AWS Scalable Web Application project.

## Files

- `architecture-diagram.drawio` - Draw.io source file for the architecture diagram
- `architecture-diagram.png` - Exported PNG image of the architecture diagram
- `architecture-diagram.svg` - Exported SVG image of the architecture diagram (optional)

## Creating the Diagram

1. Open `architecture-diagram.drawio` in Draw.io (https://app.diagrams.net/)
2. Export as PNG and/or SVG
3. Save the exported files to this directory

## Diagram Description

The architecture diagram shows:
- AWS VPC with public and private subnets across two Availability Zones
- Application Load Balancer in public subnets
- EC2 instances in private application subnets
- RDS Multi-AZ database in private database subnets
- NAT Gateways for secure outbound internet access
- CloudFront CDN and WAF protection
- Route 53 DNS configuration
- CloudWatch monitoring and SNS notifications
