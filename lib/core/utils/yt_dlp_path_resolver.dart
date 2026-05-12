import 'dart:io';

import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';

/// Резолвит абсолютный путь к бинарю yt-dlp.exe.
///
/// В dev-режиме бинарь лежит в корне проекта (`yt-dlp/yt-dlp.exe`).
/// В release-режиме — рядом с исполняемым файлом приложения.
abstract final class YtDlpPathResolver {
  static String resolve() {
    final exeDir = p.dirname(Platform.resolvedExecutable);

    // Release: рядом с .exe приложения
    final releaseCandidate = p.join(
      exeDir,
      AppConstants.ytDlpFolder,
      AppConstants.ytDlpBinary,
    );
    if (File(releaseCandidate).existsSync()) return releaseCandidate;

    // Dev: корень проекта (Directory.current)
    final devCandidate = p.join(
      Directory.current.path,
      AppConstants.ytDlpFolder,
      AppConstants.ytDlpBinary,
    );
    if (File(devCandidate).existsSync()) return devCandidate;

    throw FileSystemException(
      'yt-dlp.exe не найден ни по пути $releaseCandidate, ни по $devCandidate',
    );
  }
}
