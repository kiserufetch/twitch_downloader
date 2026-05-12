import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/utils/progress_parser.dart';
import '../../domain/entities/video_metadata.dart';
import '../models/yt_dlp_metadata_dto.dart';

/// Обёртка над процессами yt-dlp.exe и TwitchDownloaderCLI.exe.
///
/// yt-dlp отвечает за видео, TwitchDownloaderCLI — за чат (VOD chat).
/// Для каждой задачи создаётся подпапка `<uploader>/` внутри outputDir.
class YtDlpDataSource {
  final String _ytDlpPath;
  final String _chatCliPath;

  final Map<String, Process> _processes = {};

  YtDlpDataSource({
    required String ytDlpPath,
    required String chatCliPath,
  })  : _ytDlpPath = ytDlpPath,
        _chatCliPath = chatCliPath;

  /// Получает метаданные видео через `--dump-json`.
  Future<VideoMetadata> fetchMetadata(String url) async {
    final result = await Process.run(
      _ytDlpPath,
      ['--dump-json', '--no-warnings', url],
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );

    if (result.exitCode != 0) {
      throw Exception(
        'yt-dlp metadata error (code ${result.exitCode}): ${result.stderr}',
      );
    }

    final json = jsonDecode(result.stdout as String) as Map<String, dynamic>;
    return YtDlpMetadataDto.fromJson(json).toEntity();
  }

  /// Запускает скачивание видео + чат и возвращает стрим прогресса (0.0..1.0).
  ///
  /// Прогресс отслеживается по stdout yt-dlp (видео).
  /// Чат скачивается параллельно через TwitchDownloaderCLI.
  Stream<double> downloadWithProgress({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
  }) {
    late final StreamController<double> controller;

    controller = StreamController<double>(
      onCancel: () => cancel(id),
    );

    _startDownloadProcess(
      id: id,
      url: url,
      outputDir: outputDir,
      metadata: metadata,
      controller: controller,
    );

    return controller.stream;
  }

  Future<void> _startDownloadProcess({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    required StreamController<double> controller,
  }) async {
    try {
      // Папка: <outputDir>/<uploader>/
      final uploaderDir = p.join(
        outputDir,
        _sanitizeDirName(metadata.uploader ?? 'Unknown'),
      );
      await Directory(uploaderDir).create(recursive: true);

      final process = await Process.start(
        _ytDlpPath,
        [
          '--newline',
          '-o',
          '$uploaderDir/%(title)s.%(ext)s',
          url,
        ],
      );

      _processes[id] = process;

      // Параллельно запускаем скачивание чата
      _startChatDownload(
        id: id,
        url: url,
        outputDir: uploaderDir,
        metadata: metadata,
      );

      process.stdout
          .transform(const SystemEncoding().decoder)
          .transform(const LineSplitter())
          .listen(
        (line) {
          final progress = ProgressParser.parse(line);
          if (progress != null && !controller.isClosed) {
            controller.add(progress);
          }
        },
        onError: (Object error) {
          if (!controller.isClosed) controller.addError(error);
        },
      );

      process.stderr
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((_) {});

      final exitCode = await process.exitCode;
      _processes.remove(id);

      if (!controller.isClosed) {
        if (exitCode == 0) {
          controller.add(1.0);
          await controller.close();
        } else {
          controller.addError(
            Exception('yt-dlp завершился с кодом $exitCode'),
          );
          await controller.close();
        }
      }
    } catch (e) {
      _processes.remove(id);
      if (!controller.isClosed) {
        controller.addError(e);
        await controller.close();
      }
    }
  }

  /// Скачивает чат VOD через TwitchDownloaderCLI (параллельно с видео).
  Future<void> _startChatDownload({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
  }) async {
    final videoId = _extractVideoId(url);
    if (videoId == null) return;

    final safeTitle = _sanitizeFileName(metadata.title);
    final chatOutputPath = p.join(outputDir, '${safeTitle}_chat.json');

    try {
      final chatProcess = await Process.start(
        _chatCliPath,
        [
          'chatdownload',
          '--id',
          videoId,
          '-o',
          chatOutputPath,
        ],
      );

      // Храним под отдельным ключом для отмены
      _processes['${id}_chat'] = chatProcess;

      chatProcess.stderr
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((_) {});

      await chatProcess.exitCode;
      _processes.remove('${id}_chat');
    } catch (_) {
      _processes.remove('${id}_chat');
    }
  }

  /// Принудительно завершает процессы скачивания (видео + чат).
  Future<void> cancel(String id) async {
    _processes.remove(id)?.kill(ProcessSignal.sigterm);
    _processes.remove('${id}_chat')?.kill(ProcessSignal.sigterm);
  }

  /// Извлекает ID видео из Twitch URL.
  static String? _extractVideoId(String url) {
    final match = RegExp(r'twitch\.tv/videos/(\d+)').firstMatch(url);
    return match?.group(1);
  }

  static String _sanitizeDirName(String name) {
    return name.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_').trim();
  }

  static String _sanitizeFileName(String name) {
    return name
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
