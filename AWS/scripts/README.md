# Scripts

This directory contains automation scripts for the AWS Scalable Web Application project.

## Available Scripts

### user-data.sh
User data script that runs when EC2 instances are launched. This script:
- Updates system packages
- Installs NGINX web server
- Configures the web server to start automatically
- Creates a simple landing page
- Logs completion status

## Usage

### User Data Script
This script is automatically executed when:
1. New EC2 instances are launched by the Auto Scaling Group
2. The script is specified in the Launch Template

### Adding Custom Scripts
To add custom deployment scripts:
1. Create a new `.sh` file in this directory
2. Make it executable: `chmod +x your-script.sh`
3. Document its purpose in this README
4. Reference it in the appropriate deployment step

## Script Requirements

- All scripts should be executable (`chmod +x`)
- Include error handling where appropriate
- Log important actions for debugging
- Use shebang (`#!/bin/bash`) at the top
- Document parameters and dependencies
