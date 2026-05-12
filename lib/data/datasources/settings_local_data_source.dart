import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Локальное хранилище пользовательских настроек (SharedPreferences).
class SettingsLocalDataSource {
  final SharedPreferences _prefs;

  const SettingsLocalDataSource(this._prefs);

  String getOutputDir() {
    return _prefs.getString(AppConstants.prefOutputDir) ?? _defaultOutputDir();
  }

  Future<void> setOutputDir(String path) async {
    await _prefs.setString(AppConstants.prefOutputDir, path);
  }

  int getMaxConcurrent() {
    return _prefs.getInt(AppConstants.prefMaxConcurrent) ??
        AppConstants.defaultMaxConcurrent;
  }

  Future<void> setMaxConcurrent(int value) async {
    await _prefs.setInt(AppConstants.prefMaxConcurrent, value);
  }

  /// Дефолтная папка: <Документы пользователя>/Downloads/TwitchDownloader
  static String _defaultOutputDir() {
    final home = Platform.environment['USERPROFILE'] ??
        Platform.environment['HOME'] ??
        '.';
    return p.join(home, 'Downloads', AppConstants.defaultOutputDirName);
  }
}
