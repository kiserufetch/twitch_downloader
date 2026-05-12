import '../entities/video_metadata.dart';
import '../repositories/download_repository.dart';

/// Получение метаданных Twitch-видео.
class FetchMetadataUseCase {
  final DownloadRepository _repository;

  const FetchMetadataUseCase(this._repository);

  Future<VideoMetadata> call(String url) => _repository.fetchMetadata(url);
}
