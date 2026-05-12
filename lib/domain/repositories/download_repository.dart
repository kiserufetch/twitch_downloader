import '../entities/video_metadata.dart';

/// Контракт репозитория скачивания.
abstract class DownloadRepository {
  /// Получает метаданные видео по URL (через `yt-dlp --dump-json`).
  Future<VideoMetadata> fetchMetadata(String url);

  /// Запускает скачивание видео + чат и возвращает стрим прогресса (0.0..1.0).
  ///
  /// [metadata] нужен для формирования пути (папка стримера, имя файла чата).
  Stream<double> startDownload({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
  });

  /// Отменяет активную загрузку по идентификатору задачи.
  Future<void> cancelDownload(String id);
}
