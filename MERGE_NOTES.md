# Merge notes: YouTube and torrent sources

Branch `feat/torrent-youtube`. Version stays `0.3.0+3`. No speed limit, categories, reorder, English UI, sync, clipboard history, browser extension, or MSI.

## Libraries

- `youtube_explode_dart` 3.1.0 resolves one public video. The app keeps the best muxed MP4 whose height is at most 720 (YouTube’s muxed streams are often only 360p). That URL is then saved by the existing HTTP engine, with one connection so pause and resume use the `.part` file. The watch URL is resolved again on each start because the media URL expires. No playlists, no account cookies, no age-restriction bypass, and no DRM streams.
- `libtorrent_dart` 1.2.0 (libtorrent-rasterbar, published recently, Windows and Android binaries) downloads magnets and `.torrent` files. This is not a from-scratch BitTorrent stack. The first Windows build downloads `torrent-rasterbar.dll` through the package build hook and needs network access.

## Platform limitation

Torrent is implemented for Windows only. The torrent file action is hidden on Android, and a magnet typed there is rejected with `تورنت در اندروید در دسترس نیست`.

Android 10+ saves into MediaStore (`mediastore:`) and a picked folder is SAF (`saf:`). libtorrent can only write to a real directory. The app does not download torrents into a different folder. Pre-Android 10 `path:` locations are also left disabled so the action is consistently absent on Android.

`libtorrent_dart` itself lists Android ABIs. An Android build may still download `libtorrent-rasterbar.so` because `main.dart` imports the downloader and then passes `null` on Android. If that hook fails in CI, guard the import so the Android target does not compile `libtorrent_downloader.dart`.

## Schema

`download_tasks.source` (`http`, `youtube`, or `torrent`), default `http`. Schema version 3. Upgrade from 2 adds the column. Existing rows stay HTTP. No other tables changed.

YouTube rows store the canonical `https://www.youtube.com/watch?v=<id>` URL. Torrent rows store a magnet URI. A picked `.torrent` file is copied to the app support `torrent-meta/<task id>.torrent` directory and removed with the row.

## Files

- `pubspec.yaml`, `pubspec.lock`
- `lib/data/database.dart`, `lib/data/database.g.dart`, `lib/data/repositories.dart`
- `lib/domain/download_source.dart`, `lib/domain/source_links.dart`, `lib/domain/download_task.dart`, `lib/domain/download_errors.dart`, `lib/domain/add_candidates.dart`
- `lib/engine/http_download_engine.dart` (optional user agent and extra headers; defaults unchanged)
- `lib/engine/youtube_resolver.dart`, `lib/engine/torrent_downloader.dart`, `lib/engine/libtorrent_downloader.dart`
- `lib/download_controller.dart`, `lib/main.dart`
- `lib/platform/storage_gateway.dart` (Windows open/show also accepts a torrent directory)
- `lib/ui/strings.dart`, `lib/ui/widgets/add_sheet.dart`
- `test/source_links_test.dart`, `test/source_download_test.dart`, `test/repository_test.dart`

## Merge risks

- Schema version is now 3. Another branch that also moves to version 3 must combine the migrations.
- YouTube titles are sanitized for the row name. A title that loses characters can differ from the name the HTTP response would have suggested. Content-Disposition is ignored for YouTube so the title is kept.
- Torrent content keeps the name libtorrent writes. The row is updated from the file list once metadata arrives. Pause and resume inside one session use the live handle. After a process restart, libtorrent rechecks the files in the save folder.
- libtorrent is not auto-managed, and the session active-download cap is raised so the app queue remains the only limit. Completed torrents are removed from the session without deleting files, so they do not keep seeding.
- The native hook makes the first Windows compile depend on GitHub release assets for `SenZmaKi/libtorrent_dart`.
