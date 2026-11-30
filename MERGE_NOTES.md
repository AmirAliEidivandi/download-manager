# Merge notes for `feat/queue-extras`

This branch does not bump `pubspec.yaml` (`0.3.0+3` stays). It does not add torrent, YouTube, sync, a browser extension, clipboard history, or an MSI.

Do not hand-merge `lib/data/database.g.dart`. After the schema blocks below are combined with any other branch, regenerate it with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Schema

`AppDatabase.schemaVersion` moves from **2** to **3**.

`onUpgrade` still applies the version 2 step (`connections_per_file`, `download_segments`) when `from < 2`, then applies version 3 when `from < 3`:

1. `download_tasks.category_id TEXT NOT NULL DEFAULT 'general'`
2. `download_tasks.queue_order INTEGER NOT NULL DEFAULT 0`
3. `settings_entries.speed_limit_kbps INTEGER NOT NULL DEFAULT 0`
4. `settings_entries.language TEXT NOT NULL DEFAULT 'fa'`
5. New table `categories (id TEXT PRIMARY KEY, name TEXT NOT NULL, sort_order INTEGER NOT NULL DEFAULT 0)`
6. `INSERT OR IGNORE INTO categories (id, name, sort_order) VALUES ('general', 'عمومی', 0)`

Fresh databases run `createAll()` and the same category seed. Existing queued order is preserved because `queue_order` defaults to 0 and FIFO still breaks ties by `created_at`, then id. `0` KB/s means unlimited. Missing or unknown language values load as `fa`.

If another branch also claims schema version 3, keep each `from < N` block independent, give the combined database the next version, and run both column adds. These columns are new; this branch does not change the type of any existing column.

Deleting a category rewrites its tasks to `category_id = 'general'` and removes the row. The `general` row itself cannot be deleted.

## Behavior

- Speed limit is one shared token bucket for every active file and every segment. It is stored as KB/s and applied in the HTTP engine before each write.
- Categories are user data. The default row is `general` / `عمومی`. Home status filters and category filters combine. A download can be assigned from the add sheet and from the row.
- Only queued rows accept a drag. The new queued sequence is the FIFO order. Paused, downloading, failed, and completed rows keep their places.
- Settings language is `fa` (RTL, Persian digits) or `en` (LTR, western digits). Filenames and URLs are not translated. Stored error strings stay the Persian engine codes and are translated when the UI is English.

## Files

- `lib/data/database.dart`, `lib/data/database.g.dart`, `lib/data/repositories.dart`
- `lib/domain/app_settings.dart`, `lib/domain/bandwidth_limiter.dart`, `lib/domain/byte_format.dart`, `lib/domain/category.dart`, `lib/domain/download_task.dart`, `lib/domain/queue_scheduler.dart`
- `lib/engine/http_download_engine.dart`
- `lib/download_controller.dart`, `lib/app.dart`
- `lib/ui/strings.dart`, `lib/ui/pages/home_page.dart`, `lib/ui/pages/settings_page.dart`, `lib/ui/widgets/add_sheet.dart`, `lib/ui/widgets/download_row.dart`
- `test/bandwidth_limiter_test.dart`, `test/byte_format_test.dart`, `test/http_download_engine_test.dart`, `test/queue_scheduler_test.dart`, `test/repository_test.dart`, `test/widget_test.dart`

## Manual merge risk

- `database.g.dart` will conflict with any other Drift regeneration. Take the schema source and regenerate.
- `DownloadTask`, `AppSettings`, and `SettingsRepository.save` grew fields. A branch that constructs those types still compiles because the new fields have defaults, but a branch that copies the old `insert` companion or the old `DownloadTask` constructor by hand needs the new columns.
- `HttpDownloadEngine.download` gained an optional `limiter`. Call sites keep working. A branch that copied the private segment pump needs the same `limiter` argument or the speed cap will not cover that path.
- UI strings moved from direct `Fa.*` constants to `controller.copy` so the locale can change. A branch that adds a label should add both `Fa` and `En` entries and a getter on `AppCopy`.
- Home list order for queued rows now follows `queue_order` inside the existing newest-first slots. Non-queued rows stay on the created-at order.
