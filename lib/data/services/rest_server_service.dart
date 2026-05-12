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

/// Встроенный REST-сервер на shelf.
///
/// POST /api/downloads       — добавляет URL в очередь загрузок.
/// GET  /api/downloads       — возвращает текущий список задач.
/// GET  /api/downloads/:id   — возвращает одну задачу по id.
/// DELETE /api/downloads/:id — отменяет задачу.
class RestServerService {
  final DownloadBloc _downloadBloc;

  HttpServer? _server;
  int? _currentPort;
  static const _uuid = Uuid();

  RestServerService({required DownloadBloc downloadBloc})
      : _downloadBloc = downloadBloc;

  bool get isRunning => _server != null;
  int? get currentPort => _currentPort;

  Router get _router {
    final router = Router();

    router.post('/api/downloads', _handleAddDownload);
    router.get('/api/downloads', _handleListDownloads);
    router.get('/api/downloads/<id>', _handleGetDownload);
    router.delete('/api/downloads/<id>', _handleCancelDownload);

    return router;
  }

  Future<void> start({int? port}) async {
    final effectivePort = port ?? AppConstants.defaultServerPort;

    final handler = const shelf.Pipeline()
        .addMiddleware(shelf.logRequests())
        .addHandler(_router.call);

    _server = await shelf_io.serve(
      handler,
      AppConstants.serverHost,
      effectivePort,
    );
    _currentPort = effectivePort;

    // ignore: avoid_print
    print('[REST] listening on http://${_server!.address.host}:$effectivePort');
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    _currentPort = null;
  }

  /// Перезапускает сервер на другом порту.
  Future<void> restart({required int port}) async {
    await stop();
    await start(port: port);
  }

  // --------------- Хендлеры ---------------

  Future<shelf.Response> _handleAddDownload(shelf.Request request) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body) as Map<String, dynamic>;
      final url = json['url'] as String?;

      if (url == null || url.isEmpty) {
        return _json(400, {'error': 'Поле "url" обязательно'});
      }

      if (!TwitchUrlValidator.isValid(url)) {
        return _json(400, {'error': 'Невалидный Twitch URL'});
      }

      final chatOnlyRaw = json['chatOnly'];
      final chatOnly = chatOnlyRaw == true ||
          chatOnlyRaw == 1 ||
          (chatOnlyRaw is String &&
              chatOnlyRaw.toLowerCase() == 'true');

      final taskId = _uuid.v4();
      _downloadBloc.add(
        DownloadUrlSubmitted(url: url, taskId: taskId, chatOnly: chatOnly),
      );

      return _json(202, {
        'id': taskId,
        'url': url,
        'chatOnly': chatOnly,
        'status': DownloadStatus.queued.name,
      });
    } catch (e) {
      return _json(400, {'error': 'Некорректный JSON: $e'});
    }
  }

  shelf.Response _handleListDownloads(shelf.Request request) {
    return _json(200, _downloadBloc.state.tasks.map(_taskToJson).toList());
  }

  shelf.Response _handleGetDownload(shelf.Request request, String id) {
    final task =
        _downloadBloc.state.tasks.where((t) => t.id == id).firstOrNull;
    if (task == null) {
      return _json(404, {'error': 'Задача не найдена'});
    }
    return _json(200, _taskToJson(task));
  }

  shelf.Response _handleCancelDownload(shelf.Request request, String id) {
    final task =
        _downloadBloc.state.tasks.where((t) => t.id == id).firstOrNull;
    if (task == null) {
      return _json(404, {'error': 'Задача не найдена'});
    }
    _downloadBloc.add(DownloadCancelled(id));
    return _json(200, {'id': id, 'status': 'cancelled'});
  }

  // --------------- Утилиты ---------------

  static Map<String, dynamic> _taskToJson(dynamic t) {
    return {
      'id': t.id,
      'url': t.url,
      'title': t.metadata?.title,
      'uploader': t.metadata?.uploader,
      'status': t.status.name,
      'progress': t.progress,
      'error': t.errorMessage,
      'chatOnly': t.chatOnly,
      'createdAt': t.createdAt.toIso8601String(),
    };
  }

  static shelf.Response _json(int code, Object body) {
    return shelf.Response(
      code,
      body: jsonEncode(body),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
