#!/bin/bash

# Prompt for domain and redirect URL
read -p "Enter the domain name (e.g., resitdc.id): " domain
read -p "Enter APP port: " port

# Obtain SSL certificate using Certbot
sudo certbot certonly --manual --preferred-challenges=dns -d $domain

# Create Nginx config file
config_file="/etc/nginx/sites-available/$domain"
sudo touch $config_file

# Write Nginx config
echo "server {
    listen 80;
    server_name $domain;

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
    server_name $domain;

    ssl_certificate /etc/letsencrypt/live/$domain/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$domain/privkey.pem;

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
    echo "Nginx configuration reloaded."
else
    echo "Nginx configuration test failed. Please check the configuration."
fi
