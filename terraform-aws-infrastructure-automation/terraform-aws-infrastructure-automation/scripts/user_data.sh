#!/bin/bash
set -e

# Basic bootstrap for the application tier (Amazon Linux 2023)
dnf update -y
dnf install -y nginx

# Simple health check endpoint + placeholder homepage so the ALB target group
# health checks (GET /health) pass out of the box. Replace with your real
# app deployment step (Docker pull, CodeDeploy, systemd service, etc).
mkdir -p /usr/share/nginx/html
echo "OK" > /usr/share/nginx/html/health
cat > /usr/share/nginx/html/index.html << 'EOF'
<html><body><h1>App tier instance is up</h1></body></html>
EOF

# Nginx listens on 80 by default; the app tier security group expects 8080,
# so remap the listener port to match the target group.
sed -i 's/listen       80;/listen       8080;/' /etc/nginx/nginx.conf

systemctl enable nginx
systemctl start nginx
