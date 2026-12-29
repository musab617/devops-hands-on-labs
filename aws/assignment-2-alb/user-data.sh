#!/bin/bash
# User data for web-server-1. web-server-2 uses its own name and eu-north-1b.
apt-get update
apt-get install -y nginx
echo "<h1>Hello from web-server-1</h1><p>Availability Zone: eu-north-1a</p>" > /var/www/html/index.html
systemctl enable --now nginx
