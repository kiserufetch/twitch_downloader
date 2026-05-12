import '../entities/video_metadata.dart';
import '../repositories/download_repository.dart';

/// Запуск скачивания видео + чата с прогресс-стримом.
class StartDownloadUseCase {
  final DownloadRepository _repository;

  const StartDownloadUseCase(this._repository);

  Stream<double> call({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    bool chatOnly = false,
  }) {
    return _repository.startDownload(
      id: id,
      url: url,
      outputDir: outputDir,
      metadata: metadata,
      chatOnly: chatOnly,
    );
  }
}
