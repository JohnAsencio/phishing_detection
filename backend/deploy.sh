#!/bin/bash

# Deployment script for AWS EC2
# Run this script on your EC2 instance after initial setup

set -e

echo "Starting deployment..."

# Activate virtual environment
source venv/bin/activate

# Install/update dependencies
echo "Installing dependencies..."
pip install -r requirements.txt

# Restart the service
echo "Restarting service..."
sudo systemctl restart phishing-detection.service

# Check service status
echo "Checking service status..."
sudo systemctl status phishing-detection.service --no-pager

# Test the API
echo "Testing API endpoint..."
sleep 2
curl -X POST http://localhost:5000/predict \
  -H "Content-Type: application/json" \
  -d '{"url": "https://example.com"}' || echo "API test failed"

echo ""
echo "Deployment complete!"
echo "Check logs with: sudo journalctl -u phishing-detection.service -f"
