const bridgeUrl = "http://127.0.0.1:17841/download";

chrome.runtime.onInstalled.addListener(() => {
  chrome.contextMenus.create({
    id: "send-link",
    title: "ارسال پیوند به مدیر دانلود",
    contexts: ["link"],
  });
});

chrome.contextMenus.onClicked.addListener((info) => {
  if (info.menuItemId === "send-link" && info.linkUrl) {
    sendUrl(info.linkUrl);
  }
});

chrome.action.onClicked.addListener((tab) => {
  if (tab.url) {
    sendUrl(tab.url);
  }
});

async function sendUrl(url) {
  const stored = await chrome.storage.local.get("token");
  const token = typeof stored.token === "string" ? stored.token.trim() : "";
  if (!token) {
    await chrome.runtime.openOptionsPage();
    await mark(false);
    return;
  }
  try {
    const response = await fetch(bridgeUrl, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Download-Token": token,
      },
      body: JSON.stringify({ url }),
    });
    await mark(response.ok);
  } catch {
    await mark(false);
  }
}

async function mark(ok) {
  await chrome.action.setBadgeBackgroundColor({
    color: ok ? "#0D6B54" : "#8E2F2F",
  });
  await chrome.action.setBadgeText({ text: ok ? "" : "!" });
}
