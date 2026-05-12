import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Локальное хранилище пользовательских настроек (SharedPreferences).
class SettingsLocalDataSource {
  final SharedPreferences _prefs;

  const SettingsLocalDataSource(this._prefs);

  // --- Output directory ---

  String getOutputDir() {
    return _prefs.getString(AppConstants.prefOutputDir) ?? _defaultOutputDir();
  }

  Future<void> setOutputDir(String path) async {
    await _prefs.setString(AppConstants.prefOutputDir, path);
  }

  // --- Max concurrent ---

  int getMaxConcurrent() {
    return _prefs.getInt(AppConstants.prefMaxConcurrent) ??
        AppConstants.defaultMaxConcurrent;
  }

  Future<void> setMaxConcurrent(int value) async {
    await _prefs.setInt(AppConstants.prefMaxConcurrent, value);
  }

  // --- Server port ---

  int getServerPort() {
    return _prefs.getInt(AppConstants.prefServerPort) ??
        AppConstants.defaultServerPort;
  }

  Future<void> setServerPort(int port) async {
    await _prefs.setInt(AppConstants.prefServerPort, port);
  }

  // --- Server enabled ---

  bool getServerEnabled() {
    return _prefs.getBool(AppConstants.prefServerEnabled) ?? true;
  }

  Future<void> setServerEnabled(bool enabled) async {
    await _prefs.setBool(AppConstants.prefServerEnabled, enabled);
  }

  // --- Webhook URL ---

  String getWebhookUrl() {
    return _prefs.getString(AppConstants.prefWebhookUrl) ?? '';
  }

  Future<void> setWebhookUrl(String url) async {
    await _prefs.setString(AppConstants.prefWebhookUrl, url);
  }

  // --- Webhook enabled ---

  bool getWebhookEnabled() {
    return _prefs.getBool(AppConstants.prefWebhookEnabled) ?? false;
  }

  Future<void> setWebhookEnabled(bool enabled) async {
    await _prefs.setBool(AppConstants.prefWebhookEnabled, enabled);
  }

  // --- Defaults ---

  static String _defaultOutputDir() {
    final home = Platform.environment['USERPROFILE'] ??
        Platform.environment['HOME'] ??
        '.';
    return p.join(home, 'Downloads', AppConstants.defaultOutputDirName);
  }
}
