// content.js does the work (reads ../build.ts's dist/ and applies it). The
// background only tells it about URL changes it can't see itself, and styles
// tabs that were open before the extension was installed or reloaded.

// Same document, new URL (single-page apps): the matching sections may differ.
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
