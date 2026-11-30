# Merge notes: feat/desktop-bridge

Branch `feat/desktop-bridge` adds three Windows desktop features to 0.3.0. The app version is unchanged. Nothing was pushed, tagged, or released.

## Files touched

- `lib/data/database.dart`, `lib/data/database.g.dart` — settings schema 3
- `lib/data/repositories.dart` — load and save the new settings
- `lib/domain/app_settings.dart`, `lib/domain/browser_token.dart`
- `lib/download_controller.dart`, `lib/main.dart` — token creation and the loopback listener
- `lib/platform/clipboard_history.dart` — WinRT `Clipboard.GetHistoryItemsAsync`
- `lib/platform/browser_bridge.dart` — `127.0.0.1:17841`
- `lib/ui/strings.dart`, `lib/ui/widgets/add_sheet.dart`, `lib/ui/pages/settings_page.dart`
- `extension/` — Chrome Manifest V3 extension
- `installer/Package.wxs` — per-user MSI
- `.github/workflows/release.yml` — Windows job also builds the MSI
- tests for the bridge, schema migration, clipboard history, and the new sheet/settings actions

## Schema

`settings_entries` schema version is now 3. Upgrade from 2 adds:

- `accept_browser INTEGER NULL` — null means the platform default (on for Windows, off for Android)
- `browser_token TEXT NULL`

No other tables change. A missing settings row still means the same default. The first Windows launch writes a 64-character hex token. Android never shows the control and does not listen.

If another branch also moves the schema to version 3, keep both column sets and run both `addColumn` steps for `from < 3`. Do not leave the version at 2.

## Browser bridge

The app listens on `127.0.0.1:17841` only while «دریافت از مرورگر» is on. The extension posts JSON `{"url":"https://..."}` to `/download` with header `X-Download-Token`. Missing or wrong tokens get 401. Non-HTTP URLs get 400. Accepted URLs go through `DownloadController.addUrls`.

The token is shown in settings and stored by the extension in `chrome.storage.local`.

### Install the extension

1. Open `chrome://extensions`.
2. Turn on Developer mode.
3. Choose Load unpacked and select the `extension/` directory.
4. In the app, open تنظیمات and copy «رمز ارتباط».
5. Open the extension’s options and save that same token.
6. Leave «دریافت از مرورگر» on. The action button sends the current page. The link context menu sends that link.

Reload the extension after pulling this branch. The host permission is only `http://127.0.0.1:17841/*`.

## MSI

`installer/Package.wxs` is WiX 5 source. `wix build -arch x64` writes `DownloadManager-<version>.msi`. Scope is per-user. Files go to `%LOCALAPPDATA%\Programs\DownloadManager`, same place as the Inno setup. A Start menu shortcut is named «مدیر دانلود». The Inno `.exe` is unchanged.

The Windows release job installs WiX `5.0.2`, builds the MSI from `build/windows/x64/runner/Release`, and uploads it next to `DownloadManager-Setup-*.exe`. Publish now requires that exe, `DownloadManager-<version>.msi`, and the arm64 apk. It uploads those three, not every file in the artifact folder.

This checkout has the .NET runtime but not the .NET SDK, so the MSI was not compiled here. `windows-latest` has the SDK.

## Workflow merge risks

- `release.yml` no longer treats “exactly two artifacts” as success. A branch that adds another release file must extend the named setup/msi/apk checks.
- WiX `Files` inside a per-user package can fail ICE validation. If `wix build` fails on ICE, rebuild with the same command plus `-sval` rather than switching the package to per-machine.
- The tag version must be an MSI version such as `0.3.0`. A `+` build suffix is not a valid WiX version.
- Schema version 3 collides with any other branch that also picks version 3.
- Clipboard history uses the WinRT vtable for `IClipboardStatics2` (`GetHistoryItemsAsync` at slot 6) and must run on an STA thread. An MTA call returns `RO_E_UNSUPPORTED_FROM_MTA`.
- The extension and the app both hard-code port `17841` and header `X-Download-Token`.
