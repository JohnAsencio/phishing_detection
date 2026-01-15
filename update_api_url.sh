#!/bin/bash

# Script to update API URL in both background.js and popup.js
# Usage: ./update_api_url.sh "https://your-api-url.com/predict"

if [ -z "$1" ]; then
    echo "Usage: ./update_api_url.sh \"https://your-api-url.com/predict\""
    exit 1
fi

NEW_URL="$1"

# Update background.js
sed -i.bak "s|const API_URL = '.*';|const API_URL = '${NEW_URL}';|" extension/background.js

# Update popup.js
sed -i.bak "s|const API_URL = '.*';|const API_URL = '${NEW_URL}';|" extension/popup.js

echo "Updated API URL to: ${NEW_URL}"
echo "Backup files created: extension/background.js.bak, extension/popup.js.bak"
echo ""
echo "Next steps:"
echo "1. Reload the extension in Chrome (chrome://extensions/)"
echo "2. Test the extension with a website"
