import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../core/utils/progress_parser.dart';
import '../../domain/entities/video_metadata.dart';
import '../models/yt_dlp_metadata_dto.dart';

/// Обёртка над процессом yt-dlp.exe.
///
/// Управляет запуском внешнего процесса, парсингом stdout/stderr
/// и хранением ссылок на активные процессы для возможности отмены.
class YtDlpDataSource {
  final String _binaryPath;

  /// Активные процессы: taskId → Process.
  final Map<String, Process> _processes = {};

  YtDlpDataSource({required String binaryPath}) : _binaryPath = binaryPath;

  /// Получает метаданные видео через `--dump-json`.
  Future<VideoMetadata> fetchMetadata(String url) async {
    final result = await Process.run(
      _binaryPath,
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

  /// Запускает скачивание и возвращает стрим прогресса (0.0..1.0).
  ///
  /// Стрим завершается естественным образом по окончании процесса.
  /// При ненулевом exit-коде стрим выбрасывает ошибку.
  Stream<double> downloadWithProgress({
    required String id,
    required String url,
    required String outputDir,
  }) {
    late final StreamController<double> controller;

    controller = StreamController<double>(
      onCancel: () => cancel(id),
    );

    _startDownloadProcess(
      id: id,
      url: url,
      outputDir: outputDir,
      controller: controller,
    );

    return controller.stream;
  }

  Future<void> _startDownloadProcess({
    required String id,
    required String url,
    required String outputDir,
    required StreamController<double> controller,
  }) async {
    try {
      final process = await Process.start(
        _binaryPath,
        [
          '--newline',
          '--write-subs',
          '--sub-langs',
          'live_chat',
          '-o',
          '$outputDir/%(title)s.%(ext)s',
          url,
        ],
      );

      _processes[id] = process;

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
          .listen((line) {
        // stderr логируем, но не прерываем — yt-dlp пишет туда warnings
      });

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

  /// Принудительно завершает процесс скачивания.
  Future<void> cancel(String id) async {
    final process = _processes.remove(id);
    process?.kill(ProcessSignal.sigterm);
  }
}
