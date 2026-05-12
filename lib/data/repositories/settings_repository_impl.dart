import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

/// Реализация репозитория настроек — делегирует на [SettingsLocalDataSource].
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _dataSource;

  const SettingsRepositoryImpl(this._dataSource);

  @override
  Future<String> getOutputDir() async => _dataSource.getOutputDir();

  @override
  Future<void> setOutputDir(String path) => _dataSource.setOutputDir(path);

  @override
  Future<int> getMaxConcurrent() async => _dataSource.getMaxConcurrent();

  @override
  Future<void> setMaxConcurrent(int value) =>
      _dataSource.setMaxConcurrent(value);

  @override
  Future<int> getServerPort() async => _dataSource.getServerPort();

  @override
  Future<void> setServerPort(int port) => _dataSource.setServerPort(port);

  @override
  Future<bool> getServerEnabled() async => _dataSource.getServerEnabled();

  @override
  Future<void> setServerEnabled(bool enabled) =>
      _dataSource.setServerEnabled(enabled);

  @override
  Future<String> getWebhookUrl() async => _dataSource.getWebhookUrl();

  @override
  Future<void> setWebhookUrl(String url) => _dataSource.setWebhookUrl(url);

  @override
  Future<bool> getWebhookEnabled() async => _dataSource.getWebhookEnabled();

  @override
  Future<void> setWebhookEnabled(bool enabled) =>
      _dataSource.setWebhookEnabled(enabled);
}
