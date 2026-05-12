import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../data/services/webhook_service.dart';
import '../../../domain/entities/download_status.dart';
import '../../../domain/entities/download_task.dart';
import '../../../domain/entities/video_metadata.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../../../domain/usecases/cancel_download_usecase.dart';
import '../../../domain/usecases/fetch_metadata_usecase.dart';
import '../../../domain/usecases/start_download_usecase.dart';
import 'download_event.dart';
import 'download_state.dart';

/// BLoC управления очередью загрузок.
///
/// Хранит список [DownloadTask], управляет лимитом параллельных загрузок
/// (FIFO-очередь), парсит прогресс из stdout yt-dlp через стримы.
/// При завершении/ошибке задачи отправляет webhook-уведомление.
class DownloadBloc extends Bloc<DownloadEvent, DownloadState> {
  final FetchMetadataUseCase _fetchMetadata;
  final StartDownloadUseCase _startDownload;
  final CancelDownloadUseCase _cancelDownload;
  final SettingsRepository _settingsRepository;
  final WebhookService _webhookService;

  static const _uuid = Uuid();

  final Map<String, StreamSubscription<double>> _subscriptions = {};

  /// Защита от повторного запуска: ID задач, для которых уже вызван _runTask,
  /// но BLoC-стейт ещё не обновился (событие в очереди).
  final Set<String> _dispatchedIds = {};

  DownloadBloc({
    required FetchMetadataUseCase fetchMetadata,
    required StartDownloadUseCase startDownload,
    required CancelDownloadUseCase cancelDownload,
    required SettingsRepository settingsRepository,
    required WebhookService webhookService,
  })  : _fetchMetadata = fetchMetadata,
        _startDownload = startDownload,
        _cancelDownload = cancelDownload,
        _settingsRepository = settingsRepository,
        _webhookService = webhookService,
        super(const DownloadState()) {
    on<DownloadUrlSubmitted>(_onUrlSubmitted);
    on<DownloadCancelled>(_onCancelled);
    on<DownloadRemoved>(_onRemoved);
    on<MaxConcurrentChanged>(_onMaxConcurrentChanged);
    on<TaskStatusChanged>(_onTaskStatusChanged);
    on<ProgressUpdated>(_onProgressUpdated);
    on<TaskCompleted>(_onCompleted);
    on<TaskFailed>(_onFailed);
  }

  // --------------- Публичные хендлеры ---------------

  void _onUrlSubmitted(
    DownloadUrlSubmitted event,
    Emitter<DownloadState> emit,
  ) {
    final task = DownloadTask(
      id: event.taskId ?? _uuid.v4(),
      url: event.url,
      createdAt: DateTime.now(),
      chatOnly: event.chatOnly,
    );

    emit(state.copyWith(tasks: [...state.tasks, task]));
    _dispatchQueue();
  }

  void _onCancelled(
    DownloadCancelled event,
    Emitter<DownloadState> emit,
  ) {
    _subscriptions[event.id]?.cancel();
    _subscriptions.remove(event.id);
    _dispatchedIds.remove(event.id);
    _cancelDownload(event.id);

    emit(state.copyWith(
      tasks: _updateTask(
        event.id,
        (t) => t.copyWith(status: DownloadStatus.cancelled),
      ),
    ));

    _dispatchQueue();
  }

  void _onRemoved(
    DownloadRemoved event,
    Emitter<DownloadState> emit,
  ) {
    _dispatchedIds.remove(event.id);
    emit(state.copyWith(
      tasks: state.tasks.where((t) => t.id != event.id).toList(),
    ));
  }

  void _onMaxConcurrentChanged(
    MaxConcurrentChanged event,
    Emitter<DownloadState> emit,
  ) {
    emit(state.copyWith(maxConcurrent: event.value));
    _dispatchQueue();
  }

  // --------------- Внутренние хендлеры ---------------

  void _onTaskStatusChanged(
    TaskStatusChanged event,
    Emitter<DownloadState> emit,
  ) {
    emit(state.copyWith(
      tasks: _updateTask(
        event.id,
        (t) => t.copyWith(
          metadata: event.metadata ?? t.metadata,
          status: event.metadata != null
              ? DownloadStatus.downloading
              : DownloadStatus.fetchingMetadata,
        ),
      ),
    ));
  }

  void _onProgressUpdated(
    ProgressUpdated event,
    Emitter<DownloadState> emit,
  ) {
    emit(state.copyWith(
      tasks: _updateTask(
        event.id,
        (t) => t.copyWith(progress: event.progress),
      ),
    ));
  }

  void _onCompleted(
    TaskCompleted event,
    Emitter<DownloadState> emit,
  ) {
    _subscriptions.remove(event.id);
    _dispatchedIds.remove(event.id);

    final updated = _updateTask(
      event.id,
      (t) => t.copyWith(status: DownloadStatus.completed, progress: 1.0),
    );
    emit(state.copyWith(tasks: updated));

    final task = updated.where((t) => t.id == event.id).firstOrNull;
    if (task != null) _webhookService.notify(task);

    _dispatchQueue();
  }

  void _onFailed(
    TaskFailed event,
    Emitter<DownloadState> emit,
  ) {
    _subscriptions.remove(event.id);
    _dispatchedIds.remove(event.id);

    final updated = _updateTask(
      event.id,
      (t) => t.copyWith(
        status: DownloadStatus.failed,
        errorMessage: event.error,
      ),
    );
    emit(state.copyWith(tasks: updated));

    final task = updated.where((t) => t.id == event.id).firstOrNull;
    if (task != null) _webhookService.notify(task);

    _dispatchQueue();
  }

  // --------------- Очередь ---------------

  /// Запускает следующие задачи из очереди, если есть свободные слоты.
  ///
  /// [_dispatchedIds] предотвращает повторный запуск задачи, для которой
  /// уже вызван _runTask, но BLoC-событие смены статуса ещё в очереди.
  void _dispatchQueue() {
    final activeCount = state.tasks
        .where((t) =>
            t.status == DownloadStatus.fetchingMetadata ||
            t.status == DownloadStatus.downloading)
        .length;

    final queued = state.tasks
        .where((t) =>
            t.status == DownloadStatus.queued &&
            !_dispatchedIds.contains(t.id))
        .toList();

    var slotsAvailable =
        state.maxConcurrent - activeCount - _dispatchedIds.length;

    for (final task in queued) {
      if (slotsAvailable <= 0) break;
      slotsAvailable--;
      _dispatchedIds.add(task.id);
      _runTask(task.id, task.url, task.chatOnly);
    }
  }

  /// Полный цикл задачи: fetchingMetadata → метаданные → downloading → done.
  Future<void> _runTask(String id, String url, bool chatOnly) async {
    add(TaskStatusChanged(id: id));

    late final VideoMetadata metadata;
    try {
      metadata = await _fetchMetadata(url);
      add(TaskStatusChanged(id: id, metadata: metadata));
    } catch (e) {
      add(TaskFailed(id: id, error: 'Ошибка метаданных: $e'));
      return;
    }

    try {
      final outputDir = await _settingsRepository.getOutputDir();

      final stream = _startDownload(
        id: id,
        url: url,
        outputDir: outputDir,
        metadata: metadata,
        chatOnly: chatOnly,
      );

      _subscriptions[id] = stream.listen(
        (progress) => add(ProgressUpdated(id: id, progress: progress)),
        onError: (Object error) =>
            add(TaskFailed(id: id, error: error.toString())),
        onDone: () {
          final current = state.tasks.where((t) => t.id == id).firstOrNull;
          if (current != null &&
              current.status == DownloadStatus.downloading) {
            add(TaskCompleted(id));
          }
        },
      );
    } catch (e) {
      add(TaskFailed(id: id, error: 'Ошибка скачивания: $e'));
    }
  }

  // --------------- Утилиты ---------------

  List<DownloadTask> _updateTask(
    String id,
    DownloadTask Function(DownloadTask) updater,
  ) {
    return state.tasks.map((t) => t.id == id ? updater(t) : t).toList();
  }

  @override
  Future<void> close() async {
    for (final sub in _subscriptions.values) {
      await sub.cancel();
    }
    _subscriptions.clear();
    _dispatchedIds.clear();
    return super.close();
  }
}
