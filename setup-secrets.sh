#!/bin/bash

# Setup script for Docker Compose secrets
set -e

echo "Setting up Docker Compose secrets..."

# Create secrets directory if it doesn't exist
mkdir -p secrets

# Check if New Relic license key file exists
if [ ! -f "secrets/newrelic_license_key.txt" ]; then
    echo "Please enter your New Relic license key:"
    read -s NEW_RELIC_LICENSE_KEY
    echo "$NEW_RELIC_LICENSE_KEY" > secrets/newrelic_license_key.txt
    echo "New Relic license key saved to secrets/newrelic_license_key.txt"
else
    echo "New Relic license key already exists in secrets/newrelic_license_key.txt"
fi

# Set proper permissions
chmod 600 secrets/newrelic_license_key.txt

echo "Secrets setup complete!"
echo ""
echo "To run with Docker Compose secrets:"
echo "docker-compose -f docker-compose.secrets.yml up --build"
echo ""
echo "To run with environment variables (current method):"
echo "docker-compose up --build"