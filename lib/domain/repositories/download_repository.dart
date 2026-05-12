import '../entities/video_metadata.dart';

/// Контракт репозитория скачивания.
abstract class DownloadRepository {
  /// Получает метаданные видео по URL (через `yt-dlp --dump-json`).
  Future<VideoMetadata> fetchMetadata(String url);

  /// Запускает скачивание и возвращает стрим прогресса (0.0..1.0).
  ///
  /// [chatOnly]: только JSON чата через TwitchDownloaderCLI (без yt-dlp видео).
  Stream<double> startDownload({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    bool chatOnly,
  });

  /// Отменяет активную загрузку по идентификатору задачи.
  Future<void> cancelDownload(String id);
}
