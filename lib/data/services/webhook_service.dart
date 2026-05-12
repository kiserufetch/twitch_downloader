import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/download_task.dart';
import '../../domain/repositories/settings_repository.dart';

/// Отправляет HTTP-уведомления о завершении/ошибке загрузки на указанный URL.
class WebhookService {
  final SettingsRepository _settings;

  const WebhookService({required SettingsRepository settings})
      : _settings = settings;

  /// Отправляет webhook, если он включён и URL задан.
  Future<void> notify(DownloadTask task) async {
    final enabled = await _settings.getWebhookEnabled();
    if (!enabled) return;

    final url = await _settings.getWebhookUrl();
    if (url.isEmpty) return;

    final payload = {
      'event': 'download.${task.status.name}',
      'task': {
        'id': task.id,
        'url': task.url,
        'title': task.metadata?.title,
        'uploader': task.metadata?.uploader,
        'status': task.status.name,
        'error': task.errorMessage,
        'chatOnly': task.chatOnly,
      },
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
    } catch (_) {
      // Ошибки webhook не должны влиять на основной поток
    }
  }
}
