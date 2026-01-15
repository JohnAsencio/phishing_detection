# Phishing Detection System

Chrome extension with Flask backend for detecting phishing websites.

## Features

- Real-time phishing detection
- Visual badge indicators (Safe/Danger)
- Confidence scores and detection reasons
- Easy to swap in real ML models

## Project Structure

```
phishing_plugin/
├── backend/
│   ├── app.py              # Flask API server
│   ├── requirements.txt    # Python dependencies
│   └── .gitignore
├── extension/
│   ├── manifest.json       # Chrome extension manifest
│   ├── background.js       # Service worker
│   ├── popup.html          # Extension popup UI
│   ├── popup.js            # Popup logic
│   └── icons/              # Extension icons (create these)
└── README.md
```

## Setup

### Backend

```bash
cd backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python app.py
```

Server runs on `http://localhost:5000`

### Extension

1. Add icons to `extension/icons/` (16x16, 48x48, 128x128 PNG files)
2. Update `API_URL` in `background.js` and `popup.js` if needed
3. Load in Chrome: `chrome://extensions/` → Developer mode → Load unpacked
4. Test by visiting websites

## Adding a Real ML Model

Replace the `predict_phishing()` function in `app.py`:

```python
import pickle

with open('phishing_model.pkl', 'rb') as f:
    model = pickle.load(f)

def predict_phishing(url):
    features = extract_features(url)
    prediction = model.predict([features])[0]
    probability = model.predict_proba([features])[0]
    
    return {
        'is_phishing': bool(prediction),
        'confidence': float(probability[1]),
        'reasons': get_reasons(features)
    }
```

## Testing

```bash
cd backend
python test_api.py
```

## API

POST `/predict` - Check if URL is phishing
GET `/health` - Health check

## Troubleshooting

- Badge not updating: Check Flask server is running
- CORS errors: Make sure flask-cors is installed
- Connection failed: Verify API_URL in extension files

## License

MIT
