# Twitch Downloader

Настольное приложение на **Flutter (Windows)** для сохранения **записей Twitch (VOD)** и **чата** через **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** + **[TwitchDownloaderCLI](https://github.com/lay295/TwitchDownloader)**.

---

## Возможности

- Очередь загрузок с настраиваемым лимитом параллельных задач  
- Прогресс в реальном времени из потока вывода `yt-dlp`  
- Чат сохраняется как JSON через `TwitchDownloaderCLI`  
- Файлы автоматически раскладываются по папкам стримеров  
- Встроенный **REST-сервер** (порт настраивается, можно отключить)  
- **Вебхуки** — HTTP POST при завершении/ошибке загрузки  
- Настройки: папка, параллельность, порт сервера, webhook URL  

---

## Требования

- [Flutter](https://flutter.dev/) (версия SDK как в `pubspec.yaml`)  
- Сборка под **Windows**  
- В корне проекта должна быть папка **`yt-dlp/`** с файлами:
  - `yt-dlp.exe`
  - `TwitchDownloaderCLI.exe`
  - `ffmpeg.exe` (рекомендуется)

---

## Запуск

```bash
flutter pub get
flutter run -d windows
```

Сборка релиза:

```bash
flutter build windows
```

---

## Структура файлов

Загрузки организованы по имени стримера:

```
<папка_сохранения>/
└── <имя_стримера>/
    ├── Название стрима.mp4
    └── Название стрима_chat.json
```

---

## REST API

Встроенный сервер работает на `127.0.0.1` (порт настраивается, по умолчанию `8080`).  
Включается и выключается в настройках.

### Эндпоинты

#### Добавить загрузку

Необязательное поле JSON **`chatOnly`** (boolean): **только JSON чата** (без видео), для отладки TwitchDownloaderCLI. По умолчанию `false`.

```
POST /api/downloads
Content-Type: application/json

{"url": "https://www.twitch.tv/videos/123456789", "chatOnly": false}
```

**Ответ** `202`:

```json
{
  "id": "a1b2c3d4-...",
  "url": "https://www.twitch.tv/videos/123456789",
  "chatOnly": false,
  "status": "queued"
}
```

**Ошибка** `400`:

```json
{"error": "Невалидный Twitch URL"}
```

#### Список всех загрузок

```
GET /api/downloads
```

**Ответ** `200`:

```json
[
  {
    "id": "a1b2c3d4-...",
    "url": "https://www.twitch.tv/videos/123456789",
    "title": "Название стрима",
    "uploader": "имя_стримера",
    "status": "downloading",
    "progress": 0.42,
    "error": null,
    "chatOnly": false,
    "createdAt": "2026-05-12T12:00:00.000Z"
  }
]
```

#### Получить одну загрузку

```
GET /api/downloads/:id
```

**Ответ** `200`: тот же объект, что в списке. `404` — если не найдена.

#### Отменить загрузку

```
DELETE /api/downloads/:id
```

**Ответ** `200`:

```json
{"id": "a1b2c3d4-...", "status": "cancelled"}
```

---

## Вебхуки

При включении в настройках приложение отправляет HTTP POST на указанный URL при завершении или ошибке загрузки.

**Payload**:

```json
{
  "event": "download.completed",
  "task": {
    "id": "a1b2c3d4-...",
    "url": "https://www.twitch.tv/videos/123456789",
    "title": "Название стрима",
    "uploader": "имя_стримера",
    "status": "completed",
    "error": null,
    "chatOnly": false
  },
  "timestamp": "2026-05-12T12:30:00.000Z"
}
```

Значения `event`: `download.completed`, `download.failed`.

---

## Архитектура

Трёхслойная Clean Architecture: **Presentation** (BLoC, UI) → **Domain** (сущности, use cases) → **Data** (процессы yt-dlp/TwitchDownloaderCLI, SharedPreferences, Shelf REST-сервер). DI через **GetIt**.

English version: [README.md](README.md).
