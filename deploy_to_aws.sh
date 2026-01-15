#!/bin/bash

# Simple deployment script
# Pushes code to GitHub and updates AWS instance

set -e

echo "🚀 Starting deployment..."

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration - UPDATE THESE
AWS_HOST="3.144.239.13"
AWS_USER="ec2-user"
KEY_FILE="$HOME/Downloads/home.pem"
PROJECT_DIR="$HOME/phishing-detection"

# Step 1: Commit and push to Git (if there are changes)
echo -e "${BLUE}Step 1: Checking Git status...${NC}"
if [ -n "$(git status --porcelain)" ]; then
    echo "Changes detected. Committing..."
    read -p "Enter commit message (or press Enter for default): " commit_msg
    commit_msg=${commit_msg:-"Update code"}
    git add .
    git commit -m "$commit_msg"
    echo -e "${GREEN}✓ Committed changes${NC}"
else
    echo "No changes to commit"
fi

# Step 2: Push to GitHub (if remote exists)
if git remote get-url origin &>/dev/null; then
    echo -e "${BLUE}Step 2: Pushing to GitHub...${NC}"
    git push origin main
    echo -e "${GREEN}✓ Pushed to GitHub${NC}"
else
    echo "⚠️  No GitHub remote configured. Skipping push."
fi

# Step 3: Deploy to AWS
echo -e "${BLUE}Step 3: Deploying to AWS...${NC}"

# Check if key file exists
if [ ! -f "$KEY_FILE" ]; then
    echo "❌ Error: Key file not found at $KEY_FILE"
    echo "Please update KEY_FILE in this script"
    exit 1
fi

# Make sure key has correct permissions
chmod 400 "$KEY_FILE" 2>/dev/null || true

# SSH into EC2 and update
ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no "$AWS_USER@$AWS_HOST" << 'ENDSSH'
    echo "📦 Updating code on EC2..."
    
    # Navigate to project directory
    if [ -d "$HOME/phishing-detection" ]; then
        cd ~/phishing-detection
        git pull origin main
    else
        echo "⚠️  Project directory not found. Cloning..."
        git clone https://github.com/YOUR_USERNAME/phishing-detection.git ~/phishing-detection
        cd ~/phishing-detection
    fi
    
    # Update backend
    cd backend
    
    # Activate virtual environment
    if [ ! -d "venv" ]; then
        echo "Creating virtual environment..."
        python3 -m venv venv
    fi
    
    source venv/bin/activate
    
    # Install/update dependencies
    echo "📥 Installing dependencies..."
    pip install -r requirements.txt --quiet
    
    # Restart service
    echo "🔄 Restarting service..."
    sudo systemctl restart phishing-detection.service
    
    # Wait a moment
    sleep 2
    
    # Check service status
    if sudo systemctl is-active --quiet phishing-detection.service; then
        echo "✅ Service is running"
    else
        echo "❌ Service failed to start. Check logs:"
        sudo journalctl -u phishing-detection.service -n 20
        exit 1
    fi
    
    # Health check
    echo "🏥 Running health check..."
    if curl -f http://localhost:5000/health > /dev/null 2>&1; then
        echo "✅ Health check passed!"
    else
        echo "⚠️  Health check failed"
    fi
ENDSSH

echo ""
echo -e "${GREEN}🎉 Deployment complete!${NC}"
echo ""
echo "Test your API:"
echo "  curl http://$AWS_HOST/health"