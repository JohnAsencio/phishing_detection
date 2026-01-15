#!/usr/bin/env python3
"""
Simple test script to verify the Flask API is working correctly.
Run this after starting the Flask server.
"""

import requests
import json
import sys

API_URL = "http://localhost:5000/predict"

def test_predict(url, expected_phishing=False):
    """Test the /predict endpoint with a URL"""
    print(f"\nTesting URL: {url}")
    try:
        response = requests.post(
            API_URL,
            json={"url": url},
            headers={"Content-Type": "application/json"}
        )
        
        if response.status_code == 200:
            data = response.json()
            print(f"✓ Success")
            print(f"  Is Phishing: {data['is_phishing']}")
            print(f"  Confidence: {data['confidence']}")
            if data.get('reasons'):
                print(f"  Reasons: {', '.join(data['reasons'])}")
            return True
        else:
            print(f"✗ Error: {response.status_code}")
            print(f"  Response: {response.text}")
            return False
    except requests.exceptions.ConnectionError:
        print(f"✗ Connection Error: Is the Flask server running on {API_URL}?")
        return False
    except Exception as e:
        print(f"✗ Error: {str(e)}")
        return False

def test_health():
    """Test the /health endpoint"""
    print("\nTesting /health endpoint...")
    try:
        response = requests.get("http://localhost:5000/health")
        if response.status_code == 200:
            print(f"✓ Health check passed: {response.json()}")
            return True
        else:
            print(f"✗ Health check failed: {response.status_code}")
            return False
    except Exception as e:
        print(f"✗ Health check error: {str(e)}")
        return False

if __name__ == "__main__":
    print("=" * 50)
    print("Phishing Detection API Test")
    print("=" * 50)
    
    # Test health endpoint
    health_ok = test_health()
    
    if not health_ok:
        print("\n⚠️  Health check failed. Make sure the server is running.")
        sys.exit(1)
    
    # Test various URLs
    test_cases = [
        ("https://google.com", False),  # Safe
        ("https://example.com", False),  # Safe
        ("http://192.168.1.1/login", True),  # IP address - suspicious
        ("https://very-long-suspicious-domain-name-that-exceeds-fifty-characters.com", True),  # Long URL
        ("https://user@example.com", True),  # Contains @
    ]
    
    print("\n" + "=" * 50)
    print("Testing /predict endpoint")
    print("=" * 50)
    
    results = []
    for url, _ in test_cases:
        results.append(test_predict(url))
    
    print("\n" + "=" * 50)
    print("Test Summary")
    print("=" * 50)
    passed = sum(results)
    total = len(results)
    print(f"Passed: {passed}/{total}")
    
    if passed == total:
        print("✓ All tests passed!")
        sys.exit(0)
    else:
        print("✗ Some tests failed")
        sys.exit(1)
