import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/download_status.dart';
import '../../domain/entities/download_task.dart';
import '../bloc/download/download_bloc.dart';
import '../bloc/download/download_event.dart';
import 'status_chip.dart';

/// Элемент списка загрузок: превью, метаданные, прогресс-бар, действия.
class DownloadListItem extends StatelessWidget {
  final DownloadTask task;

  const DownloadListItem({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Превью
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 120,
                height: 68,
                child: _buildThumbnail(),
              ),
            ),
            const SizedBox(width: 12),

            // Основной контент
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.chatOnly)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'Режим: только чат',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.tertiary,
                        ),
                      ),
                    ),
                  // Название
                  Text(
                    task.metadata?.title ?? task.url,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Автор + длительность
                  if (task.metadata != null)
                    Text(
                      _metaLine(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 8),

                  // Прогресс-бар
                  if (task.status == DownloadStatus.downloading ||
                      task.status == DownloadStatus.fetchingMetadata)
                    LinearProgressIndicator(
                      value: task.status == DownloadStatus.fetchingMetadata
                          ? null
                          : task.progress,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),

                  if (task.status == DownloadStatus.downloading)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${(task.progress * 100).toStringAsFixed(1)}%',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),

                  // Ошибка
                  if (task.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        task.errorMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),

            // Статус + действия
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(status: task.status),
                const SizedBox(height: 4),
                _buildActions(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final url = task.metadata?.thumbnailUrl;
    if (url != null && url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, _) => _placeholderIcon(),
        errorWidget: (_, _, _) => _placeholderIcon(),
      );
    }
    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return Container(
      color: Colors.deepPurple.withValues(alpha: 0.1),
      child: const Center(
        child: Icon(Icons.videocam_outlined, size: 32, color: Colors.deepPurple),
      ),
    );
  }

  String _metaLine() {
    final parts = <String>[];
    if (task.metadata?.uploader != null) parts.add(task.metadata!.uploader!);
    if (task.metadata?.duration != null) {
      parts.add(_formatDuration(task.metadata!.duration!));
    }
    return parts.join(' · ');
  }

  static String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Widget _buildActions(BuildContext context) {
    final bloc = context.read<DownloadBloc>();
    final canCancel = task.status == DownloadStatus.queued ||
        task.status == DownloadStatus.fetchingMetadata ||
        task.status == DownloadStatus.downloading;

    final canRemove = task.status == DownloadStatus.completed ||
        task.status == DownloadStatus.failed ||
        task.status == DownloadStatus.cancelled;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canCancel)
          IconButton(
            icon: const Icon(Icons.cancel_outlined, size: 20),
            tooltip: 'Отменить',
            onPressed: () => bloc.add(DownloadCancelled(task.id)),
          ),
        if (canRemove)
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: 'Убрать',
            onPressed: () => bloc.add(DownloadRemoved(task.id)),
          ),
      ],
    );
  }
}
