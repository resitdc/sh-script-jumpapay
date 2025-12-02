#!/bin/bash

# Set your Cloudflare API Token and Zone ID
CLOUDFLARE_API_TOKEN="fpM6DX-ksaRcn0it0srcRXHfihXysI_QW-mvdY0o"
ZONE_ID="55d852d7354b1b34564893cbd95e3541"
DOMAIN="jumpapay.com"

# Prompt for subdomain and other parameters
echo "Enter the subdomain you want to create and verify (example: subdomain):"
read SUBDOMAIN

FULL_SUBDOMAIN="$SUBDOMAIN.$DOMAIN"

# Prompt for APP port
read -p "Enter APP port: " port

# Step 1: DNS Verification using Certbot
echo "Starting DNS verification for $FULL_SUBDOMAIN..."

sudo certbot certonly --dns-cloudflare \
  --dns-cloudflare-credentials /etc/letsencrypt/cloudflare.ini \
  -d "$FULL_SUBDOMAIN" \
  --non-interactive --agree-tos --email admin@gamaloka.com

if [ $? -eq 0 ]; then
  echo "SSL certificate for $FULL_SUBDOMAIN successfully created and verified!"
else
  echo "Failed to create SSL certificate for $FULL_SUBDOMAIN."
  exit 1
fi

# Step 2: Create Nginx Configuration
echo "Creating Nginx configuration for $FULL_SUBDOMAIN..."

config_file="/etc/nginx/sites-available/$FULL_SUBDOMAIN"
sudo touch $config_file

# Write Nginx config
echo "server {
    listen 80;
    server_name $FULL_SUBDOMAIN;

    add_header X-Robots-Tag \"noindex, nofollow\";

    location / {
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header Host \$host;
        proxy_pass http://localhost:$port;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection \"upgrade\";
    }
}

server {
    listen 443 ssl;
    server_name $FULL_SUBDOMAIN;

    add_header X-Robots-Tag \"noindex, nofollow\";

    ssl_certificate /etc/letsencrypt/live/$FULL_SUBDOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$FULL_SUBDOMAIN/privkey.pem;

    # SSL configurations

    location / {
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header Host \$host;
        proxy_pass http://localhost:$port;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection \"upgrade\";
    }
}" | sudo tee $config_file

# Create symlink to enable config
sudo ln -s $config_file /etc/nginx/sites-enabled/

# Test Nginx configuration
sudo nginx -t

if [ $? -eq 0 ]; then
    # Reload Nginx if the configuration is valid
    sudo systemctl reload nginx
    echo "Nginx configuration reloaded successfully."
else
    echo "Nginx configuration test failed. Please check the configuration."
    exit 1
fi

echo "Subdomain $FULL_SUBDOMAIN with SSL and Nginx configuration set up successfully!"
