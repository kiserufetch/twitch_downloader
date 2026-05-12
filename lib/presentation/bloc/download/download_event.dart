import 'package:equatable/equatable.dart';

import '../../../domain/entities/video_metadata.dart';

sealed class DownloadEvent extends Equatable {
  const DownloadEvent();

  @override
  List<Object?> get props => [];
}

/// Пользователь (или REST-сервер) отправил URL на скачивание.
class DownloadUrlSubmitted extends DownloadEvent {
  final String url;
  final String? taskId;

  /// Только чат (JSON), без видео — для отладки.
  final bool chatOnly;

  const DownloadUrlSubmitted({
    required this.url,
    this.taskId,
    this.chatOnly = false,
  });

  @override
  List<Object?> get props => [url, taskId, chatOnly];
}

/// Отмена конкретной загрузки.
class DownloadCancelled extends DownloadEvent {
  final String id;
  const DownloadCancelled(this.id);

  @override
  List<Object?> get props => [id];
}

/// Удаление задачи из списка (завершённой / отменённой / с ошибкой).
class DownloadRemoved extends DownloadEvent {
  final String id;
  const DownloadRemoved(this.id);

  @override
  List<Object?> get props => [id];
}

/// Обновление лимита параллельных загрузок.
class MaxConcurrentChanged extends DownloadEvent {
  final int value;
  const MaxConcurrentChanged(this.value);

  @override
  List<Object?> get props => [value];
}

// --- Внутренние события (генерируются самим BLoC) ---

class TaskStatusChanged extends DownloadEvent {
  final String id;
  final VideoMetadata? metadata;
  const TaskStatusChanged({required this.id, this.metadata});

  @override
  List<Object?> get props => [id, metadata];
}

class ProgressUpdated extends DownloadEvent {
  final String id;
  final double progress;
  const ProgressUpdated({required this.id, required this.progress});

  @override
  List<Object?> get props => [id, progress];
}

class TaskCompleted extends DownloadEvent {
  final String id;
  const TaskCompleted(this.id);

  @override
  List<Object?> get props => [id];
}

class TaskFailed extends DownloadEvent {
  final String id;
  final String error;
  const TaskFailed({required this.id, required this.error});

  @override
  List<Object?> get props => [id, error];
}
