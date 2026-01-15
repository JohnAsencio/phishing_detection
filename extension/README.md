# Chrome Extension - AI Phishing Detection

## Installation Instructions

### For End Users (Downloading the Extension)

1. **Download the Extension:**
   - Download the extension folder as a ZIP file
   - Extract it to a location on your computer

2. **Load in Chrome:**
   - Open Google Chrome
   - Navigate to `chrome://extensions/`
   - Enable "Developer mode" (toggle in the top-right corner)
   - Click "Load unpacked"
   - Select the extracted `extension` folder
   - The extension should now appear in your extensions list

3. **Configure API Endpoint:**
   - Open `background.js` in a text editor
   - Find the line: `const API_URL = 'http://localhost:5000/predict';`
   - Replace with your AWS backend URL: `const API_URL = 'https://your-aws-domain.com/predict';`
   - Open `popup.js` and make the same change
   - Reload the extension in Chrome

4. **Create Icons (Required):**
   - Create an `icons` folder in the extension directory
   - Add three PNG images:
     - `icon16.png` (16x16 pixels)
     - `icon48.png` (48x48 pixels)
     - `icon128.png` (128x128 pixels)
   - You can use any image editor or online tool to create these

### For Developers

See the main `README.md` for development setup instructions.

## Features

- Real-time URL analysis as you browse
- Visual badge indicators (OK = Safe, !! = Danger)
- Detailed popup with confidence scores
- Detection reasons and explanations

## Usage

1. The extension automatically analyzes URLs as you browse
2. Check the badge icon in the Chrome toolbar:
   - **OK** (Green) = Safe website
   - **!!** (Red) = Potential phishing site
   - **?** (Orange) = Error or loading
3. Click the extension icon to see detailed information including:
   - Safety status
   - Confidence score
   - Detection reasons

## Troubleshooting

- **Badge not updating:** Ensure the backend API is running and accessible
- **API connection errors:** Verify the API_URL in both `background.js` and `popup.js`
- **CORS errors:** Ensure the backend has CORS enabled and allows requests from Chrome extensions
