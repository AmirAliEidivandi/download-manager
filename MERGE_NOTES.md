# Merge notes

These notes came from the feature branches merged into 0.4.0. Schema versions are sequential so each branch's columns and tables stay.

## Schema

Published 0.3.0 databases are version 2. The combined database is version 6 once every feature is merged:

- `< 2` connections per file and `download_segments`
- `< 3` categories, queue order, speed limit, language (`feat/queue-extras`)
- `< 4` browser receive and token (`feat/desktop-bridge`)
- `< 5` nearby identity and paired devices (`feat/nearby-sync`)
- `< 6` download source (`feat/torrent-youtube`)

Do not hand-merge `lib/data/database.g.dart`. Regenerate it with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

`0` KB/s means unlimited. Missing or unknown language values load as `fa`. A null `accept_browser` means on for Windows and off for Android. The default category is `general` / `عمومی` and cannot be deleted.

## Queue extras

Speed limit is one shared token bucket for every active file and every segment. Only queued rows accept a drag. Settings language is `fa` or `en`. New labels need both `Fa` and `En` entries and a getter on `AppCopy`.

## Desktop bridge

Windows clipboard history, a Chrome MV3 extension, and a per-user WiX MSI. The app listens on `127.0.0.1:17841` with header `X-Download-Token`. The extension and the app both hard-code that port. WiX `5.0.2` builds `DownloadManager-<version>.msi`. If ICE validation fails, rebuild with `-sval`. The tag version must not include a `+` build suffix.

## Nearby sync

LAN pairing with a 6-digit code. UDP `47821`, TCP `47822`. Files stay on the device that accepts the URL. The queue payload must not include local paths.

## YouTube and torrent

YouTube progressive MP4 up to 720p goes through the existing HTTP engine. Torrents use `libtorrent_dart` on Windows only. The torrent action stays hidden on Android.
