import 'package:equatable/equatable.dart';

import '../../../domain/entities/download_task.dart';

/// Состояние очереди загрузок.
class DownloadState extends Equatable {
  final List<DownloadTask> tasks;
  final int maxConcurrent;

  const DownloadState({
    this.tasks = const [],
    this.maxConcurrent = 2,
  });

  DownloadState copyWith({
    List<DownloadTask>? tasks,
    int? maxConcurrent,
  }) {
    return DownloadState(
      tasks: tasks ?? this.tasks,
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
    );
  }

  @override
  List<Object?> get props => [tasks, maxConcurrent];
}
