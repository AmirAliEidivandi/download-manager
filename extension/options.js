const tokenField = document.querySelector("#token");
const status = document.querySelector("#status");

chrome.storage.local.get("token").then((stored) => {
  if (typeof stored.token === "string") {
    tokenField.value = stored.token;
  }
});

document.querySelector("#save").addEventListener("click", async () => {
  const token = tokenField.value.trim();
  await chrome.storage.local.set({ token });
  status.textContent = token ? "رمز ذخیره شد." : "رمز پاک شد.";
});
