import 'package:flutter/material.dart';

import '../../domain/entities/download_status.dart';

/// Цветной чип-индикатор текущего статуса задачи.
class StatusChip extends StatelessWidget {
  final DownloadStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = _resolve(status);
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.15),
      side: BorderSide(color: color.withValues(alpha: 0.4)),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
    );
  }

  static (String, Color) _resolve(DownloadStatus status) {
    return switch (status) {
      DownloadStatus.queued => ('В очереди', Colors.grey),
      DownloadStatus.fetchingMetadata => ('Метаданные...', Colors.orange),
      DownloadStatus.downloading => ('Загрузка', Colors.blue),
      DownloadStatus.completed => ('Готово', Colors.green),
      DownloadStatus.failed => ('Ошибка', Colors.red),
      DownloadStatus.cancelled => ('Отменено', Colors.brown),
    };
  }
}
