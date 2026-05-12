import '../repositories/download_repository.dart';

/// Отмена активной загрузки.
class CancelDownloadUseCase {
  final DownloadRepository _repository;

  const CancelDownloadUseCase(this._repository);

  Future<void> call(String id) => _repository.cancelDownload(id);
}
