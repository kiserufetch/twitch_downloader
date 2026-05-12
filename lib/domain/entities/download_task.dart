import 'package:equatable/equatable.dart';

import 'download_status.dart';
import 'video_metadata.dart';

/// Задача скачивания — основная доменная сущность.
class DownloadTask extends Equatable {
  final String id;
  final String url;
  final VideoMetadata? metadata;
  final DownloadStatus status;
  final double progress;
  final String? errorMessage;
  final DateTime createdAt;

  /// Только JSON чата (без видео), для отладки TwitchDownloaderCLI.
  final bool chatOnly;

  const DownloadTask({
    required this.id,
    required this.url,
    this.metadata,
    this.status = DownloadStatus.queued,
    this.progress = 0.0,
    this.errorMessage,
    required this.createdAt,
    this.chatOnly = false,
  });

  DownloadTask copyWith({
    String? id,
    String? url,
    VideoMetadata? metadata,
    DownloadStatus? status,
    double? progress,
    String? errorMessage,
    DateTime? createdAt,
    bool? chatOnly,
  }) {
    return DownloadTask(
      id: id ?? this.id,
      url: url ?? this.url,
      metadata: metadata ?? this.metadata,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      chatOnly: chatOnly ?? this.chatOnly,
    );
  }

  @override
  List<Object?> get props => [
        id,
        url,
        metadata,
        status,
        progress,
        errorMessage,
        createdAt,
        chatOnly,
      ];
}
