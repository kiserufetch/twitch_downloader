import 'package:equatable/equatable.dart';

/// Метаданные Twitch-видео, полученные через `yt-dlp --dump-json`.
class VideoMetadata extends Equatable {
  final String title;
  final String? thumbnailUrl;
  final Duration? duration;
  final String? uploader;

  const VideoMetadata({
    required this.title,
    this.thumbnailUrl,
    this.duration,
    this.uploader,
  });

  @override
  List<Object?> get props => [title, thumbnailUrl, duration, uploader];
}
