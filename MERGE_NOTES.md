# Nearby queue sharing

Two devices on the same LAN can pair with a 6-digit code, see each other's download queue, and send a URL into the other queue. There is no account and no file transfer. The file stays on the device whose queue accepted the URL.

## Protocol

All sockets bind to IPv4 loopback and private addresses only:

- `10.0.0.0/8`
- `172.16.0.0/12`
- `192.168.0.0/16`
- `169.254.0.0/16`
- `127.0.0.1`

Public addresses and `0.0.0.0` are not bound. A request whose remote address is not loopback or private is treated as unauthenticated.

HTTP calls use `DIRECT` (they do not follow `HTTP_PROXY`) and do not follow redirects, so the pairing code is not sent off the LAN.

### UDP discovery

The discoverable device listens for one JSON datagram.

Request:

```json
{"v":1,"op":"find","code":"123456"}
```

Reply, only when the code matches and the sender is loopback or private:

```json
{"v":1,"op":"here","id":"<device id>","name":"<device name>","port":47822}
```

Malformed datagrams and wrong codes get no reply. The reply does not repeat the code.

### HTTP API

Every request must send header `X-Pairing-Code` with this device's 6-digit code. Persian and Arabic digits are normalized before the compare.

- Missing, wrong, or non-LAN: `401` and an empty body. Nothing is stored.
- Authenticated but malformed (bad JSON, body over 4096 bytes, missing fields, non-HTTP URL): `400` and an empty body. Nothing is stored.
- Unknown path or method: `404` and an empty body.

`POST /v1/pair`

```json
{"id":"<caller id>","name":"<caller name>","port":47822,"code":"<caller code>"}
```

The host is the TCP source address, not a field in the body. Success returns this device's `id`, `name`, and listening port.

`GET /v1/queue`

```json
{"tasks":[{"id":"","url":"","fileName":"","status":"queued","bytesReceived":0,"totalBytes":null}]}
```

Canceled rows are omitted. Directory paths and file bytes are not included.

`POST /v1/queue`

```json
{"url":"https://example.com/file.zip"}
```

Success returns `{"accepted":1}` or `{"accepted":0}` when the link is already active. The URL goes through `DownloadController.addUrls`.

### Pairing

1. The host turns on «شناسایی در شبکه محلی» and shows its saved 6-digit code.
2. The other device types that code. This app broadcasts a UDP find, then calls `POST /v1/pair` with its own id, name, listen port, and code.
3. Each side stores the peer locally. The row stays until that user taps حذف.
4. A successful pair turns discoverable on here so the other device can call back.
5. «مشاهده صف» loads `GET /v1/queue`. «فرستادن به صف» calls `POST /v1/queue` on the peer.

## Ports

| Use | Transport | Port |
| --- | --- | --- |
| Discovery | UDP | 47821 |
| Queue API | TCP | 47822 |

Both are fixed. A second instance on the same machine cannot bind them. Android acquires a Wi-Fi multicast lock while listening so discovery broadcasts are delivered.

## Drift

`schemaVersion` is **3**. `settings_entries` is unchanged.

New tables:

- `nearby_identities`: `id` (integer PK, always 1), `device_id`, `device_name`, `pairing_code`, `discoverable`
- `paired_devices`: `id` (text PK), `name`, `host`, `port`, `pairing_code`, `paired_at`

`onCreate` builds both. `onUpgrade` when `from < 3` creates both. The version 2 migration (connections per file and segments) is unchanged.

## Files touched

- `lib/data/database.dart`, `lib/data/database.g.dart`
- `lib/data/nearby_repository.dart`
- `lib/nearby/pairing_code.dart`
- `lib/nearby/lan_address.dart`
- `lib/nearby/nearby_models.dart`
- `lib/nearby/nearby_api.dart`
- `lib/nearby/nearby_server.dart`
- `lib/nearby/nearby_client.dart`
- `lib/nearby/nearby_controller.dart`
- `lib/ui/strings.dart`
- `lib/ui/pages/settings_page.dart`
- `lib/ui/pages/nearby_section.dart`
- `lib/ui/pages/nearby_queue_page.dart`
- `lib/ui/pages/home_page.dart`
- `lib/app.dart`
- `lib/main.dart`
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/downloadmanager/app/PlatformBridge.kt` (`setMulticastLock`)
- `test/nearby_api_test.dart`

Version in `pubspec.yaml` stays `0.3.0+3`.

## Merge risks

- Another branch that also sets `schemaVersion` to 3 must combine the `onUpgrade` steps, then regenerate `database.g.dart`. Do not hand-merge that file.
- `settings_page.dart`, `strings.dart`, `home_page.dart`, `main.dart`, `app.dart`, `AndroidManifest.xml`, and `PlatformBridge.kt` are shared with other feature branches.
- Keep UDP `47821` and TCP `47822` unique across branches.
- Windows Firewall can still block inbound discovery and the API. This branch does not change the installer.
- The queue payload must stay free of local paths. Do not start sending file bytes from these endpoints.
