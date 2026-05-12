import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/twitch_url_validator.dart';
import '../../domain/entities/download_status.dart';
import '../../presentation/bloc/download/download_bloc.dart';
import '../../presentation/bloc/download/download_event.dart';

/// Встроенный REST-сервер на shelf (localhost:8080).
///
/// POST /api/downloads — добавляет URL в очередь загрузок.
/// GET  /api/downloads — возвращает текущий список задач.
class RestServerService {
  final DownloadBloc _downloadBloc;

  HttpServer? _server;
  static const _uuid = Uuid();

  RestServerService({required DownloadBloc downloadBloc})
      : _downloadBloc = downloadBloc;

  Router get _router {
    final router = Router();

    router.post('/api/downloads', _handleAddDownload);
    router.get('/api/downloads', _handleListDownloads);

    return router;
  }

  Future<void> start() async {
    final handler = const shelf.Pipeline()
        .addMiddleware(shelf.logRequests())
        .addHandler(_router.call);

    _server = await shelf_io.serve(
      handler,
      AppConstants.serverHost,
      AppConstants.serverPort,
    );

    // ignore: avoid_print
    print('[REST] listening on http://${_server!.address.host}:${_server!.port}');
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  // --------------- Хендлеры ---------------

  Future<shelf.Response> _handleAddDownload(shelf.Request request) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final url = json['url'] as String?;

      if (url == null || url.isEmpty) {
        return shelf.Response(
          400,
          body: jsonEncode({'error': 'Поле "url" обязательно'}),
          headers: _jsonHeaders,
        );
      }

      if (!TwitchUrlValidator.isValid(url)) {
        return shelf.Response(
          400,
          body: jsonEncode({'error': 'Невалидный Twitch URL'}),
          headers: _jsonHeaders,
        );
      }

      final taskId = _uuid.v4();
      _downloadBloc.add(DownloadUrlSubmitted(url: url, taskId: taskId));

      return shelf.Response(
        202,
        body: jsonEncode({
          'id': taskId,
          'url': url,
          'status': DownloadStatus.queued.name,
        }),
        headers: _jsonHeaders,
      );
    } catch (e) {
      return shelf.Response(
        400,
        body: jsonEncode({'error': 'Некорректный JSON: $e'}),
        headers: _jsonHeaders,
      );
    }
  }

  shelf.Response _handleListDownloads(shelf.Request request) {
    final tasks = _downloadBloc.state.tasks.map((t) {
      return {
        'id': t.id,
        'url': t.url,
        'title': t.metadata?.title,
        'status': t.status.name,
        'progress': t.progress,
        'error': t.errorMessage,
        'createdAt': t.createdAt.toIso8601String(),
      };
    }).toList();

    return shelf.Response.ok(
      jsonEncode(tasks),
      headers: _jsonHeaders,
    );
  }

  static const _jsonHeaders = {'Content-Type': 'application/json'};
}
