import '../entities/video_metadata.dart';

/// Контракт репозитория скачивания.
///
/// Абстрагирует работу с yt-dlp от BLoC — позволяет подменить
/// реализацию без изменения бизнес-логики.
abstract class DownloadRepository {
  /// Получает метаданные видео по URL (через `yt-dlp --dump-json`).
  Future<VideoMetadata> fetchMetadata(String url);

  /// Запускает скачивание и возвращает стрим прогресса (0.0..1.0).
  ///
  /// [id] — идентификатор задачи (для отмены).
  /// [url] — URL Twitch-видео.
  /// [outputDir] — директория для сохранения файлов.
  Stream<double> startDownload({
    required String id,
    required String url,
    required String outputDir,
  });

  /// Отменяет активную загрузку по идентификатору задачи.
  Future<void> cancelDownload(String id);
}
