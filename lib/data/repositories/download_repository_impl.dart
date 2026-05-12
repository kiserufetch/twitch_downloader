import '../../domain/entities/video_metadata.dart';
import '../../domain/repositories/download_repository.dart';
import '../datasources/yt_dlp_data_source.dart';

/// Реализация репозитория скачивания — делегирует на [YtDlpDataSource].
class DownloadRepositoryImpl implements DownloadRepository {
  final YtDlpDataSource _dataSource;

  const DownloadRepositoryImpl(this._dataSource);

  @override
  Future<VideoMetadata> fetchMetadata(String url) =>
      _dataSource.fetchMetadata(url);

  @override
  Stream<double> startDownload({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    bool chatOnly = false,
  }) {
    return _dataSource.downloadWithProgress(
      id: id,
      url: url,
      outputDir: outputDir,
      metadata: metadata,
      chatOnly: chatOnly,
    );
  }

  @override
  Future<void> cancelDownload(String id) => _dataSource.cancel(id);
}
