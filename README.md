# Twitch Downloader

Desktop app for saving **Twitch VODs** and **VOD chat replay** using **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** + **[TwitchDownloaderCLI](https://github.com/lay295/TwitchDownloader)** under the hood. Built with Flutter for **Windows**.

---

## Highlights

- Queue downloads with a configurable parallel limit  
- Live progress from `yt-dlp` stdout  
- Chat saved as JSON via `TwitchDownloaderCLI`  
- Files organized into per-streamer folders automatically  
- Local REST API (configurable port, on/off in settings)  
- Webhooks — HTTP POST on download complete/fail  
- Settings: output folder, concurrent downloads, server port, webhook URL  

---

## Requirements

- [Flutter](https://flutter.dev/) (SDK matching `pubspec.yaml`)  
- Windows desktop toolchain  
- **`yt-dlp/`** folder in the project root containing:
  - `yt-dlp.exe`
  - `TwitchDownloaderCLI.exe`
  - `ffmpeg.exe` (recommended)

---

## Quick start

```bash
flutter pub get
flutter run -d windows
```

Release build:

```bash
flutter build windows
```

---

## Output structure

Downloads are organized by streamer name:

```
<output_dir>/
└── <streamer_name>/
    ├── Stream Title Here.mp4
    └── Stream Title Here_chat.json
```

---

## REST API

The built-in server runs on `127.0.0.1` (port configurable in settings, default `8080`).  
Can be enabled/disabled from Settings.

### Endpoints

#### Add a download

Optional JSON field **`chatOnly`** (boolean): **chat JSON only** (no video), for debugging TwitchDownloaderCLI. Default `false`.

```
POST /api/downloads
Content-Type: application/json

{"url": "https://www.twitch.tv/videos/123456789", "chatOnly": false}
```

**Response** `202 Accepted`:

```json
{
  "id": "a1b2c3d4-...",
  "url": "https://www.twitch.tv/videos/123456789",
  "chatOnly": false,
  "status": "queued"
}
```

**Error** `400`:

```json
{"error": "Невалидный Twitch URL"}
```

#### List all downloads

```
GET /api/downloads
```

**Response** `200`:

```json
[
  {
    "id": "a1b2c3d4-...",
    "url": "https://www.twitch.tv/videos/123456789",
    "title": "Stream Title",
    "uploader": "streamer_name",
    "status": "downloading",
    "progress": 0.42,
    "error": null,
    "chatOnly": false,
    "createdAt": "2026-05-12T12:00:00.000Z"
  }
]
```

#### Get a single download

```
GET /api/downloads/:id
```

**Response** `200`: same object as in the list. `404` if not found.

#### Cancel a download

```
DELETE /api/downloads/:id
```

**Response** `200`:

```json
{"id": "a1b2c3d4-...", "status": "cancelled"}
```

---

## Webhooks

When enabled in Settings, the app sends an HTTP POST to the configured URL on download completion or failure.

**Payload**:

```json
{
  "event": "download.completed",
  "task": {
    "id": "a1b2c3d4-...",
    "url": "https://www.twitch.tv/videos/123456789",
    "title": "Stream Title",
    "uploader": "streamer_name",
    "status": "completed",
    "error": null,
    "chatOnly": false
  },
  "timestamp": "2026-05-12T12:30:00.000Z"
}
```

Possible `event` values: `download.completed`, `download.failed`.

---

## Architecture

Three-layer Clean Architecture: **Presentation** (BLoC, UI) → **Domain** (entities, use cases) → **Data** (yt-dlp process, TwitchDownloaderCLI, SharedPreferences, Shelf REST server). DI via **GetIt**.

Russian documentation: [README_RU.md](README_RU.md).
