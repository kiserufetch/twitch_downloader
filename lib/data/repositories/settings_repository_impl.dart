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
}
