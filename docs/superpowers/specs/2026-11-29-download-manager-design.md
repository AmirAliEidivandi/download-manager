# Download manager design

Date: 2026-11-29
Status: approved
Version: 0.1.0

## Product

Persian RTL download manager. Two independent local apps from one Flutter codebase: Windows and Android. No sync between devices.

| Item | Value |
| --- | --- |
| Display name | مدیر دانلود |
| Dart package | download_manager |
| Android applicationId | com.downloadmanager.app |
| Version | 0.1.0 |
| Android minSdk | 26 |
| Android targetSdk | latest Flutter default |
| Release APK ABI | arm64-v8a only |

## v1 behavior

HTTP and HTTPS only. One connection per file. Several files may download at once.

The queue is FIFO by creation time.

Concurrency is a setting from 1 to 5. The default is 3.

Pause and resume are supported. The partial file is `{name}.part` beside the destination. It is renamed to the final name only when the download completes.

On app start, tasks left in `downloading` go back to `queued` and auto-start if a slot is free. `paused` stays paused.

Resume uses `Range` when the server supports it and `ETag` / `Last-Modified` still match. If the server does not support `Range`, the retry starts over and replaces the partial file.

Network errors, disk full, HTTP 403, and HTTP 404 set status `failed` with a short Persian error on the row and a retry action.

Save location is one current folder in settings:

- Windows default: the user's Downloads folder. The user can pick any other folder.
- Android default: public `Downloads/مدیر دانلود`. On API 29+ this is MediaStore `RELATIVE_PATH` `Download/مدیر دانلود`. On API 26–28 it is the public Downloads directory plus that subfolder, using the legacy write permission. If the user picks a custom folder, persist the SAF tree URI and use it for later downloads.

Android: while any download is active, a foreground service with a persistent notification keeps the work alive when the screen locks. The notification goes away when nothing is downloading.

Windows: closing the window while a download is active hides the app to the system tray. Closing when nothing is downloading exits the app. Quit from the tray menu aborts active connections and keeps `.part` files.

### Clipboard add

- The button reads the current clipboard text only. It does not read Windows clipboard history.
- Extract `http` and `https` URLs, dedupe within that text, and strip trailing punctuation `. , ) ] ;`.
- Show a checklist. Every new link is selected by default.
- The confirm button label `افزودن (ن)` adds only the selected links to the tail of the queue.
- A URL already queued, downloading, or paused is shown, unchecked, disabled, and not added again.
- A URL that already completed may be added again. The new file gets a ` (2)` suffix before the extension.
- Empty clipboard or no URLs: message `لینکی پیدا نشد`.
- The same sheet has one text field to type or paste a single link.

### Filename

1. `Content-Disposition` `filename*` UTF-8, if present.
2. Otherwise the last URL path segment, URL-decoded.
3. Otherwise `download` plus the task id.

Strip Windows-illegal characters `\ / : * ? " < > |` and control characters. If the final name already exists, append ` (2)`, ` (3)`, and so on, before the extension.

## Screens

The UI is Persian and full RTL.

### 1. Download list (home)

Filters: همه، در حال دانلود، در انتظار، تمام‌شده، ناموفق.

App bar title: مدیر دانلود. Actions: add, settings.

Each row shows the file name, status, a progress bar (indeterminate when the total is unknown), received/total, and speed while the download is active.

Row actions:

| Status | Actions |
| --- | --- |
| downloading | توقف، لغو |
| queued and paused | ادامه، لغو |
| failed | تلاش دوباره، لغو |
| completed | باز کردن فایل، نمایش در پوشه، حذف |

Cancel removes the row and deletes the `.part` file.

Delete on a completed file asks whether to delete the file too or only the row.

Empty state: a short Persian sentence plus `افزودن از کلیپ‌بورد`.

### 2. Add sheet

Specified under clipboard add above.

### 3. Settings

Current save folder with a change button. Max concurrent downloads, 1–5.

### Status labels

| Status | Label |
| --- | --- |
| queued | در انتظار |
| downloading | در حال دانلود |
| paused | متوقف |
| completed | تمام‌شده |
| failed | ناموفق |

### Visual design

Light, quiet, and readable.

| Token | Value |
| --- | --- |
| Background | `#F6F4EF` |
| Text | `#1C1B19` |
| Accent | `#0F6E56` |
| Danger | `#9F2D2D` |
| Paused / warning | `#8A5A00` |

Font: Vazirmatn, bundled in the app.

Full RTL.

Rows are separated by a hairline, not heavy cards.

Font sizes are logical pixels: body 14, title 16, meta 12. Spacing scale: 4, 8, 12, 16, 24. Flutter has no rem; do not invent a CSS rem system.

Persian digits and Persian units. Example size text: `۴۵ مگابایت از ۱۲۰ مگابایت`. Example speed: `۱٫۲ مگابایت بر ثانیه`. Filenames and URLs stay in their original script.

## Data model

`DownloadTask`:

| Field | Type |
| --- | --- |
| id | uuid |
| url | string |
| fileName | string |
| directory | platform locator string |
| status | queued, downloading, paused, completed, failed, canceled |
| bytesReceived | int |
| totalBytes | int, nullable |
| etag | string, nullable |
| lastModified | string, nullable |
| resumable | bool |
| errorMessage | string, nullable |
| createdAt | datetime |
| updatedAt | datetime |

Speed is computed, not stored.

Settings: `maxConcurrent` default 3, and the save location.

Persistence: SQLite via drift. State survives restart.

## Suggested layout

```
lib/main.dart
lib/app.dart
lib/domain/          models, url parser, filename, queue scheduler
lib/engine/          http download
lib/data/            drift
lib/platform/        storage, tray, foreground
lib/ui/              theme, pages, widgets
test/                unit tests
installer/setup.iss  Inno Setup, per-user Setup.exe
.github/workflows/release.yml
```

## Release

Do not run a real release. Secrets do not need to be present.

The repository must be public. The keystore is not committed. GitHub secrets are `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, and `KEY_PASSWORD`.

Release signing is wired from those environment variables when they are present. Debug and local builds must still compile without them.

Workflow on tag `v*`:

- `windows-latest` builds a Flutter Windows release and wraps it with Inno Setup. Asset name: `DownloadManager-Setup-<version>.exe`.
- `ubuntu-latest` builds `flutter build apk --release --target-platform android-arm64 --split-per-abi`. Asset name: `DownloadManager-<version>-arm64-v8a.apk`.

## Out of scope

Device sync, segmented multi-connection downloads, torrent, YouTube, Win+V clipboard history, a browser extension, MSI, speed limit, categories, drag reorder, an English UI, iOS, and accounts.

## Implementation order

1. `flutter create` for Windows and Android, bundle Vazirmatn, Persian RTL theme, empty home page.
2. Domain: models, clipboard URL parser, filename sanitizer, queue scheduler, unit tests.
3. Drift SQLite repository and settings.
4. Download engine. Test against a local mock HTTP server: full download, resume after interrupt, a no-range server that restarts from zero, and HTTP 404.
5. Three screens wired to the real queue and engine.
6. Platform save folders, Android foreground service and notification, Windows tray behavior.
7. `installer/setup.iss`, `.github/workflows/release.yml`, and a short Persian README.
