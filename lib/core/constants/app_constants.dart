/// Глобальные константы приложения.
abstract final class AppConstants {
  static const int defaultServerPort = 8080;
  static const String serverHost = '127.0.0.1';

  static const String ytDlpBinary = 'yt-dlp.exe';
  static const String twitchDownloaderCliBinary = 'TwitchDownloaderCLI.exe';
  static const String ytDlpFolder = 'yt-dlp';

  static const int defaultMaxConcurrent = 2;
  static const String defaultOutputDirName = 'TwitchDownloader';

  // Ключи SharedPreferences
  static const String prefOutputDir = 'output_dir';
  static const String prefMaxConcurrent = 'max_concurrent';
  static const String prefServerPort = 'server_port';
  static const String prefServerEnabled = 'server_enabled';
  static const String prefWebhookUrl = 'webhook_url';
  static const String prefWebhookEnabled = 'webhook_enabled';
}
