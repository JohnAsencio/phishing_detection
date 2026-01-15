async function loadStatus() {
  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    
    if (!tab || !tab.url) {
      showError('No active tab found');
      return;
    }

    if (tab.url.startsWith('chrome://') || 
        tab.url.startsWith('chrome-extension://') ||
        tab.url.startsWith('edge://') ||
        tab.url.startsWith('about:')) {
      showStatus('safe', 'Internal Page', 0, [], tab.url);
      return;
    }
    const result = await chrome.storage.local.get(`result_${tab.id}`);
    const cachedData = result[`result_${tab.id}`];

    if (cachedData && (Date.now() - cachedData.timestamp) < 60000) {
      showStatus(
        cachedData.is_phishing ? 'danger' : 'safe',
        cachedData.is_phishing ? '⚠️ DANGER' : '✓ SAFE',
        cachedData.confidence,
        cachedData.reasons || [],
        cachedData.url
      );
    } else {
      await fetchStatus(tab.url, tab.id);
    }

  } catch (error) {
    console.error('Error loading status:', error);
    showError('Failed to load status');
  }
}

async function fetchStatus(url, tabId) {
  const API_URL = 'http://3.144.239.13/predict';
  
  try {
    const response = await fetch(API_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ url: url })
    });

    if (!response.ok) {
      throw new Error(`API error: ${response.status}`);
    }

    const data = await response.json();
    
    chrome.storage.local.set({
      [`result_${tabId}`]: {
        is_phishing: data.is_phishing,
        confidence: data.confidence,
        reasons: data.reasons || [],
        url: url,
        timestamp: Date.now()
      }
    });

    showStatus(
      data.is_phishing ? 'danger' : 'safe',
      data.is_phishing ? '⚠️ DANGER' : '✓ SAFE',
      data.confidence,
      data.reasons || [],
      url
    );

  } catch (error) {
    console.error('API fetch error:', error);
    showError('Failed to connect to detection service');
  }
}

function showStatus(status, text, confidence, reasons, url) {
  const statusCard = document.getElementById('statusCard');
  const urlDisplay = document.getElementById('urlDisplay');
  const reasonsDiv = document.getElementById('reasons');

  statusCard.className = `status-card status-${status}`;
  statusCard.innerHTML = `
    <div class="status-text">${text}</div>
    <div class="confidence">Confidence: ${(confidence * 100).toFixed(0)}%</div>
  `;

  urlDisplay.textContent = url;
  urlDisplay.style.display = 'block';

  if (reasons && reasons.length > 0) {
    reasonsDiv.innerHTML = `
      <h3>Detection Reasons:</h3>
      <ul>
        ${reasons.map(reason => `<li>${reason}</li>`).join('')}
      </ul>
    `;
    reasonsDiv.style.display = 'block';
  } else {
    reasonsDiv.style.display = 'none';
  }
}

function showError(message) {
  const statusCard = document.getElementById('statusCard');
  statusCard.className = 'status-card status-loading';
  statusCard.innerHTML = `
    <div class="status-text">${message}</div>
  `;
}

document.addEventListener('DOMContentLoaded', loadStatus);
