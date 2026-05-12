import '../../domain/entities/video_metadata.dart';

/// DTO для парсинга JSON-ответа `yt-dlp --dump-json`.
class YtDlpMetadataDto {
  final String title;
  final String? thumbnail;
  final double? durationSeconds;
  final String? uploader;

  const YtDlpMetadataDto({
    required this.title,
    this.thumbnail,
    this.durationSeconds,
    this.uploader,
  });

  factory YtDlpMetadataDto.fromJson(Map<String, dynamic> json) {
    return YtDlpMetadataDto(
      title: json['title'] as String? ?? 'Без названия',
      thumbnail: json['thumbnail'] as String?,
      durationSeconds: (json['duration'] as num?)?.toDouble(),
      uploader: json['uploader'] as String?,
    );
  }

  VideoMetadata toEntity() {
    return VideoMetadata(
      title: title,
      thumbnailUrl: thumbnail,
      duration: durationSeconds != null
          ? Duration(seconds: durationSeconds!.round())
          : null,
      uploader: uploader,
    );
  }
}
