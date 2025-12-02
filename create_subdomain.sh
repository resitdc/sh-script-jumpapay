#!/bin/bash

# Set your Cloudflare API Token and Zone ID
CLOUDFLARE_API_TOKEN="fpM6DX-ksaRcn0it0srcRXHfihXysI_QW-mvdY0o"
ZONE_ID="55d852d7354b1b34564893cbd95e3541"
DOMAIN="gamaloka.com"

# Prompt for the subdomain name
echo "Enter the subdomain you want to create (example : ganteng.resitdc.id):"
read SUBDOMAIN

# Construct the full subdomain
FULL_SUBDOMAIN="$SUBDOMAIN.$DOMAIN"

# Create the DNS record
RESPONSE=$(curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
     -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
     -H "Content-Type: application/json" \
     --data '{
       "type": "A",
       "name": "'"$FULL_SUBDOMAIN"'",
       "content": "109.123.232.35",
       "ttl": 1,
       "proxied": true
     }')

# Check the response for success
if [ "$(echo $RESPONSE | jq -r '.success')" = "true" ]; then
  echo "Subdomain $FULL_SUBDOMAIN created successfully!"
else
  echo "Failed to create subdomain. Response:"
  echo $RESPONSE | jq
fi
