/// Контракт репозитория пользовательских настроек.
abstract class SettingsRepository {
  Future<String> getOutputDir();
  Future<void> setOutputDir(String path);

  Future<int> getMaxConcurrent();
  Future<void> setMaxConcurrent(int value);

  Future<int> getServerPort();
  Future<void> setServerPort(int port);

  Future<bool> getServerEnabled();
  Future<void> setServerEnabled(bool enabled);

  Future<String> getWebhookUrl();
  Future<void> setWebhookUrl(String url);

  Future<bool> getWebhookEnabled();
  Future<void> setWebhookEnabled(bool enabled);
}
