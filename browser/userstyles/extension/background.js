// Tells content.js when the URL changes and styles tabs that were already open

// Same page, new URL (single-page apps)
for (const ev of [chrome.webNavigation.onHistoryStateUpdated, chrome.webNavigation.onReferenceFragmentUpdated]) {
  ev.addListener(({ tabId, frameId }) => {
    chrome.tabs.sendMessage(tabId, { type: "refresh" }, { frameId }).catch(() => {});
  });
}

chrome.runtime.onInstalled.addListener(async () => {
  const files = chrome.runtime.getManifest().content_scripts[0].js;
  for (const tab of await chrome.tabs.query({ url: ["http://*/*", "https://*/*"] })) {
    chrome.scripting.executeScript({ target: { tabId: tab.id, allFrames: true }, files }).catch(() => {});
  }
});
