import 'dart:io';

import 'package:path/path.dart' as p;

import '../constants/app_constants.dart';

/// Резолвит абсолютные пути к бинарям yt-dlp.exe и TwitchDownloaderCLI.exe.
///
/// В dev-режиме бинари лежат в корне проекта (`yt-dlp/`).
/// В release-режиме — рядом с исполняемым файлом приложения.
abstract final class YtDlpPathResolver {
  static String resolveYtDlp() => _resolve(AppConstants.ytDlpBinary);

  static String resolveChatCli() =>
      _resolve(AppConstants.twitchDownloaderCliBinary);

  static String _resolve(String binary) {
    final exeDir = p.dirname(Platform.resolvedExecutable);

    final releaseCandidate =
        p.join(exeDir, AppConstants.ytDlpFolder, binary);
    if (File(releaseCandidate).existsSync()) return releaseCandidate;

    final devCandidate =
        p.join(Directory.current.path, AppConstants.ytDlpFolder, binary);
    if (File(devCandidate).existsSync()) return devCandidate;

    throw FileSystemException(
      '$binary не найден ни по пути $releaseCandidate, ни по $devCandidate',
    );
  }
}
