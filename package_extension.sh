#!/bin/bash

# Script to package extension for Chrome Web Store submission
# Usage: ./package_extension.sh

echo "Packaging extension for Chrome Web Store..."

# Check if extension directory exists
if [ ! -d "extension" ]; then
    echo "Error: extension directory not found"
    exit 1
fi

# Create temporary directory
TEMP_DIR=$(mktemp -d)
echo "Using temporary directory: $TEMP_DIR"

# Copy extension files
echo "Copying extension files..."
cp -r extension/* "$TEMP_DIR/"

# Remove development files
echo "Removing development files..."
cd "$TEMP_DIR"
rm -f README.md
rm -rf .git
rm -f .DS_Store
find . -name "*.bak" -delete
find . -name "*.backup" -delete

# Check for required files
echo "Checking required files..."
if [ ! -f "manifest.json" ]; then
    echo "Error: manifest.json not found"
    exit 1
fi

if [ ! -f "background.js" ]; then
    echo "Error: background.js not found"
    exit 1
fi

if [ ! -f "popup.html" ]; then
    echo "Error: popup.html not found"
    exit 1
fi

# Check for icons
if [ ! -d "icons" ] || [ ! -f "icons/icon16.png" ] || [ ! -f "icons/icon48.png" ] || [ ! -f "icons/icon128.png" ]; then
    echo "Warning: Icons may be missing. Make sure icons/icon16.png, icon48.png, and icon128.png exist"
fi

# Create ZIP file
cd ..
ZIP_NAME="phishing-detection-extension-$(date +%Y%m%d).zip"
echo "Creating ZIP file: $ZIP_NAME"
cd "$TEMP_DIR"
zip -r "../../$ZIP_NAME" . -x "*.DS_Store" "*.git*" "README.md" "*.bak" "*.backup"

# Clean up
cd ../..
rm -rf "$TEMP_DIR"

echo ""
echo "✓ Extension packaged successfully!"
echo "✓ File: $ZIP_NAME"
echo ""
echo "Next steps:"
echo "1. Verify the ZIP file contains all necessary files"
echo "2. Test the extension by loading the ZIP in Chrome (unzip first)"
echo "3. Upload to Chrome Web Store Developer Dashboard"
echo ""
echo "To test locally:"
echo "  unzip $ZIP_NAME -d test-extension"
echo "  Load test-extension folder in Chrome (chrome://extensions/)"