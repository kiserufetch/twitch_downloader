/// Состояния жизненного цикла задачи скачивания.
enum DownloadStatus {
  queued,
  fetchingMetadata,
  downloading,
  completed,
  failed,
  cancelled,
}
