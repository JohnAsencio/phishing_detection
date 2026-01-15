from flask import Flask, request, jsonify
from flask_cors import CORS
import re
from urllib.parse import urlparse

app = Flask(__name__)
CORS(app)  # Enable CORS for Chrome extension

def predict_phishing(url):
    # Basic heuristics for now, can swap in a real model later
    reasons = []
    score = 0.0
    
    if len(url) > 50:
        reasons.append("URL length exceeds 50 characters")
        score += 0.3
    
    if '@' in url:
        reasons.append("URL contains '@' symbol")
        score += 0.4
    
    parsed = urlparse(url)
    hostname = parsed.netloc or parsed.path.split('/')[0]
    ip_pattern = r'^(\d{1,3}\.){3}\d{1,3}$'
    if re.match(ip_pattern, hostname):
        reasons.append("URL uses IP address instead of domain")
        score += 0.5
    
    suspicious_tlds = ['.tk', '.ml', '.ga', '.cf', '.gq']
    if any(tld in url.lower() for tld in suspicious_tlds):
        reasons.append("Suspicious TLD detected")
        score += 0.2
    
    if hostname.count('.') > 2:
        reasons.append("Multiple subdomains detected")
        score += 0.2
    
    shorteners = ['bit.ly', 'tinyurl.com', 'goo.gl', 't.co', 'ow.ly']
    if any(shortener in hostname.lower() for shortener in shorteners):
        reasons.append("URL shortening service detected")
        score += 0.1
    
    confidence = min(score, 1.0)
    is_phishing = confidence > 0.5
    
    return {
        'is_phishing': is_phishing,
        'confidence': round(confidence, 2),
        'reasons': reasons
    }

@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.get_json()
        
        if not data or 'url' not in data:
            return jsonify({
                'error': 'Missing URL parameter'
            }), 400
        
        url = data['url']
        
        if not url or not isinstance(url, str):
            return jsonify({
                'error': 'Invalid URL parameter'
            }), 400
        
        result = predict_phishing(url)
        
        return jsonify(result), 200
        
    except Exception as e:
        return jsonify({
            'error': f'Internal server error: {str(e)}'
        }), 500

@app.route('/', methods=['GET'])
def index():
    return jsonify({
        'service': 'Phishing Detection API',
        'endpoints': {
            'POST /predict': 'Check if URL is phishing',
            'GET /health': 'Health check'
        }
    }), 200

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'healthy'}), 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
