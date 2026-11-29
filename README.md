# مدیر دانلود

نسخه ۰.۱.۰. یک برنامهٔ محلی برای ویندوز و اندروید، با صف دانلود HTTP/HTTPS. بین دستگاه‌ها همگام‌سازی نمی‌شود.

## ساخت

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter analyze
flutter build windows --release
flutter build apk --release --target-platform android-arm64 --split-per-abi
```

نصب‌کنندهٔ ویندوز با Inno Setup و فایل `installer/setup.iss` ساخته می‌شود و فقط برای کاربر جاری است.

## انتشار

مخزن گیت‌هاب باید عمومی باشد تا Action انتشار روی برچسب `v*` اجرا شود. فایل keystore را commit نکنید.

Secrets لازم:

- `KEYSTORE_BASE64`
- `KEYSTORE_PASSWORD`
- `KEY_ALIAS`
- `KEY_PASSWORD`

اگر این مقدارها نباشند، ساخت محلی و ساخت release همچنان با امضای debug کامپایل می‌شود. خروجی‌ها:

- `DownloadManager-Setup-<version>.exe`
- `DownloadManager-<version>-arm64-v8a.apk`
