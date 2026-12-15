// background.js — FreeTube Safari Extension
//
// Receives messages from content.js and navigates the active tab to the
// freetube:// deep link. browser.tabs.update is permitted from the background
// service worker without a user gesture, unlike window.location in content scripts.

browser.runtime.onMessage.addListener(function (message, sender) {
  if (message.action === 'openInFreeTube' && message.videoID) {
    var tabId = sender.tab && sender.tab.id;
    var url = 'freetube://video/' + message.videoID;
    if (tabId !== undefined && tabId !== null) {
      browser.tabs.update(tabId, { url: url });
    }
  }
});
