# Twitch Downloader

Desktop app for saving **Twitch VODs** and **live chat replay** (subs) using **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** under the hood. Built with Flutter for **Windows**.

---

## Highlights

- Queue downloads with a configurable parallel limit  
- Live progress from `yt-dlp` stdout  
- Local REST API on **127.0.0.1:8080** to enqueue jobs from scripts or other tools  
- Settings: output folder and concurrent downloads  

---

## Requirements

- [Flutter](https://flutter.dev/) (SDK matching `pubspec.yaml`)  
- Windows desktop toolchain  
- **`yt-dlp/yt-dlp.exe`** in the project root (bundled layout). FFmpeg alongside it is recommended for full compatibility  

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

## REST API

Base URL: `http://127.0.0.1:8080`

| Method | Path | Description |
|--------|------|-------------|
| `POST` | `/api/downloads` | Body: `{"url": "https://www.twitch.tv/videos/..."}`. Returns `202` with task `id`. |
| `GET` | `/api/downloads` | Current download queue as JSON. |

Invalid or non-Twitch URLs respond with `400`.

---

Russian documentation: [README_RU.md](README_RU.md).
