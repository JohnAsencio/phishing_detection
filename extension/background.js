const API_URL = 'http://3.144.239.13/predict';
chrome.tabs.onUpdated.addListener(async (tabId, changeInfo, tab) => {
  // Only process when page has finished loading
  if (changeInfo.status === 'complete' && tab.url) {
    try {
      if (tab.url.startsWith('chrome://') || 
          tab.url.startsWith('chrome-extension://') ||
          tab.url.startsWith('edge://') ||
          tab.url.startsWith('about:')) {
        setBadgeSafe();
        return;
      }
      const response = await fetch(API_URL, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ url: tab.url })
      });

      if (!response.ok) {
        throw new Error(`API error: ${response.status}`);
      }

      const data = await response.json();
      
      if (data.is_phishing) {
        setBadgeDanger();
      } else {
        setBadgeSafe();
      }
      chrome.storage.local.set({ 
        [`result_${tabId}`]: {
          is_phishing: data.is_phishing,
          confidence: data.confidence,
          reasons: data.reasons || [],
          url: tab.url,
          timestamp: Date.now()
        }
      });

    } catch (error) {
      console.error('Phishing detection error:', error);
      setBadgeNeutral();
    }
  }
});

function setBadgeDanger() {
  chrome.action.setBadgeText({ text: '!!' });
  chrome.action.setBadgeBackgroundColor({ color: '#FF0000' });
}

function setBadgeSafe() {
  chrome.action.setBadgeText({ text: 'OK' });
  chrome.action.setBadgeBackgroundColor({ color: '#00FF00' });
}

function setBadgeNeutral() {
  chrome.action.setBadgeText({ text: '?' });
  chrome.action.setBadgeBackgroundColor({ color: '#FFA500' });
}
chrome.tabs.onRemoved.addListener((tabId) => {
  chrome.storage.local.remove(`result_${tabId}`);
});
