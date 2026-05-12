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
///
/// Чат качается **после** успешного видео: так проще отловить ошибки CLI,
/// и не нужен интерактивный `--collision Prompt` (из‑за него в фоне
/// получался пустой файл).
class YtDlpDataSource {
  final String _ytDlpPath;
  final String _chatCliPath;
  final String _ffmpegDir;

  final Map<String, Process> _processes = {};

  YtDlpDataSource({
    required String ytDlpPath,
    required String chatCliPath,
  })  : _ytDlpPath = ytDlpPath,
        _chatCliPath = chatCliPath,
        _ffmpegDir = p.dirname(ytDlpPath);

  /// Масштаб прогресса yt-dlp; хвост резервируется под скачивание чата.
  static const double _videoProgressFactor = 0.88;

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

  /// Видео + чат или только чат ([chatOnly]).
  Stream<double> downloadWithProgress({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    bool chatOnly = false,
  }) {
    late final StreamController<double> controller;

    controller = StreamController<double>(
      onCancel: () => cancel(id),
    );

    if (chatOnly) {
      _startChatOnly(id: id, url: url, outputDir: outputDir, metadata: metadata, controller: controller);
    } else {
      _startVideoThenChat(
        id: id,
        url: url,
        outputDir: outputDir,
        metadata: metadata,
        controller: controller,
      );
    }

    return controller.stream;
  }

  Future<void> _startChatOnly({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    required StreamController<double> controller,
  }) async {
    try {
      final uploaderDir = p.join(
        outputDir,
        _sanitizeDirName(metadata.uploader ?? 'Unknown'),
      );
      await Directory(uploaderDir).create(recursive: true);

      final chatOutputPath =
          _chatOutputPath(uploaderDir: uploaderDir, metadata: metadata);

      if (!controller.isClosed) controller.add(0.08);

      await _downloadChatVerified(id: id, url: url, outputPath: chatOutputPath);

      if (!controller.isClosed) {
        controller.add(1.0);
        await controller.close();
      }
    } catch (e) {
      if (!controller.isClosed) {
        controller.addError(e);
        await controller.close();
      }
    }
  }

  Future<void> _startVideoThenChat({
    required String id,
    required String url,
    required String outputDir,
    required VideoMetadata metadata,
    required StreamController<double> controller,
  }) async {
    try {
      final uploaderDir = p.join(
        outputDir,
        _sanitizeDirName(metadata.uploader ?? 'Unknown'),
      );
      await Directory(uploaderDir).create(recursive: true);

      final chatOutputPath =
          _chatOutputPath(uploaderDir: uploaderDir, metadata: metadata);

      final process = await Process.start(
        _ytDlpPath,
        [
          '--newline',
          '--no-part',
          '--retries',
          '3',
          '--ffmpeg-location',
          _ffmpegDir,
          '--downloader',
          'ffmpeg',
          '-o',
          '$uploaderDir/%(title)s.%(ext)s',
          url,
        ],
      );

      _processes[id] = process;

      process.stdout
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter())
          .listen(
        (line) {
          final progress = ProgressParser.parse(line);
          if (progress != null && !controller.isClosed) {
            controller.add(progress * _videoProgressFactor);
          }
        },
        onError: (Object error) {
          if (!controller.isClosed) controller.addError(error);
        },
      );

      final stderrBuffer = StringBuffer();
      process.stderr
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter())
          .listen((line) {
        stderrBuffer.writeln(line);
        final progress = ProgressParser.parse(line);
        if (progress != null && !controller.isClosed) {
          controller.add(progress * _videoProgressFactor);
        }
      });

      final exitCode = await process.exitCode;
      _processes.remove(id);

      if (controller.isClosed) return;

      if (exitCode != 0) {
        final stderr = stderrBuffer.toString().trim();
        controller.addError(
          Exception(
            'yt-dlp завершился с кодом $exitCode'
            '${stderr.isNotEmpty ? '\n$stderr' : ''}',
          ),
        );
        await controller.close();
        return;
      }

      // Резервируем хвост прогресса под чат
      if (!controller.isClosed) controller.add(_videoProgressFactor);

      try {
        await _downloadChatVerified(id: id, url: url, outputPath: chatOutputPath);
      } catch (e) {
        controller.addError(
          Exception(
            'Видео сохранено, ошибка чата: $e',
          ),
        );
        await controller.close();
        return;
      }

      controller.add(1.0);
      await controller.close();
    } catch (e) {
      _processes.remove(id);
      if (!controller.isClosed) {
        controller.addError(e);
        await controller.close();
      }
    }
  }

  /// TwitchDownloaderCLI: неинтерактивный режим + полный URL (клипы и VOD).
  Future<void> _downloadChatVerified({
    required String id,
    required String url,
    required String outputPath,
  }) async {
    final stderrBuf = StringBuffer();

    final proc = await Process.start(
      _chatCliPath,
      [
        'chatdownload',
        '-u',
        url,
        '-o',
        outputPath,
        '--collision',
        'Overwrite',
        '--banner',
        'false',
      ],
    );

    _processes['${id}_chat'] = proc;

    proc.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((_) {});

    proc.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((line) => stderrBuf.writeln(line));

    final code = await proc.exitCode;
    _processes.remove('${id}_chat');

    final file = File(outputPath);
    final exists = file.existsSync();
    final len = exists ? await file.length() : 0;

    if (code != 0 || len < 12) {
      throw Exception(
        'TwitchDownloaderCLI chatdownload: код=$code, размер=$len байт.\n'
        '${stderrBuf.toString().trim()}',
      );
    }
  }

  static String _chatOutputPath({
    required String uploaderDir,
    required VideoMetadata metadata,
  }) {
    final safeTitle = _sanitizeFileName(metadata.title);
    return p.join(uploaderDir, '${safeTitle}_chat.json');
  }

  Future<void> cancel(String id) async {
    _processes.remove(id)?.kill(ProcessSignal.sigterm);
    _processes.remove('${id}_chat')?.kill(ProcessSignal.sigterm);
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
