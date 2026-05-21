#!/bin/bash

# AWS Scalable Web Application - User Data Script
# This script configures the EC2 instance to run a web server

# Update system packages
yum update -y

# Install NGINX web server
yum install -y nginx

# Enable NGINX to start on boot
systemctl enable nginx

# Start NGINX service
systemctl start nginx

# Create a simple landing page
echo "<h1>Scalable AWS Web Application</h1>" > /usr/share/nginx/html/index.html

# Add instance information to the page
echo "<p>Server is running on EC2 instance in private subnet</p>" >> /usr/share/nginx/html/index.html
echo "<p>This instance is managed by AWS Systems Manager Session Manager</p>" >> /usr/share/nginx/html/index.html

# Optional: Install additional packages if needed
# yum install -y python3 git

# Optional: Clone application code from repository
# git clone https://github.com/yourusername/your-repo.git /var/www/html

# Optional: Configure NGINX for your application
# cp /path/to/nginx.conf /etc/nginx/nginx.conf
# systemctl restart nginx

# Log completion
echo "User data script completed successfully" >> /var/log/user-data.log
