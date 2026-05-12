import 'package:equatable/equatable.dart';

/// Базовый класс ошибок доменного слоя.
sealed class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Ошибка при получении метаданных от yt-dlp.
class MetadataFailure extends Failure {
  const MetadataFailure(super.message);
}

/// Ошибка при скачивании видео/чата.
class DownloadFailure extends Failure {
  const DownloadFailure(super.message);
}

/// Ошибка при работе с настройками.
class SettingsFailure extends Failure {
  const SettingsFailure(super.message);
}
