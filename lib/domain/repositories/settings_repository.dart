/// Контракт репозитория пользовательских настроек.
abstract class SettingsRepository {
  Future<String> getOutputDir();
  Future<void> setOutputDir(String path);

  Future<int> getMaxConcurrent();
  Future<void> setMaxConcurrent(int value);
}
