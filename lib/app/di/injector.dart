import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/yt_dlp_path_resolver.dart';
import '../../data/datasources/settings_local_data_source.dart';
import '../../data/datasources/yt_dlp_data_source.dart';
import '../../data/repositories/download_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/services/rest_server_service.dart';
import '../../data/services/webhook_service.dart';
import '../../domain/repositories/download_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/cancel_download_usecase.dart';
import '../../domain/usecases/fetch_metadata_usecase.dart';
import '../../domain/usecases/start_download_usecase.dart';
import '../../presentation/bloc/download/download_bloc.dart';
import '../../presentation/bloc/settings/settings_bloc.dart';

final sl = GetIt.instance;

/// Регистрация всех зависимостей в GetIt.
///
/// Вызывается один раз в `main()` до `runApp()`.
Future<void> setupInjector() async {
  // --- External ---
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // --- DataSources ---
  sl.registerLazySingleton<YtDlpDataSource>(
    () => YtDlpDataSource(
      ytDlpPath: YtDlpPathResolver.resolveYtDlp(),
      chatCliPath: YtDlpPathResolver.resolveChatCli(),
    ),
  );

  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(sl<SharedPreferences>()),
  );

  // --- Repositories ---
  sl.registerLazySingleton<DownloadRepository>(
    () => DownloadRepositoryImpl(sl<YtDlpDataSource>()),
  );

  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
  );

  // --- Services ---
  sl.registerLazySingleton<WebhookService>(
    () => WebhookService(settings: sl<SettingsRepository>()),
  );

  // --- UseCases ---
  sl.registerFactory(
    () => FetchMetadataUseCase(sl<DownloadRepository>()),
  );
  sl.registerFactory(
    () => StartDownloadUseCase(sl<DownloadRepository>()),
  );
  sl.registerFactory(
    () => CancelDownloadUseCase(sl<DownloadRepository>()),
  );

  // --- BLoC ---
  sl.registerLazySingleton<DownloadBloc>(
    () => DownloadBloc(
      fetchMetadata: sl<FetchMetadataUseCase>(),
      startDownload: sl<StartDownloadUseCase>(),
      cancelDownload: sl<CancelDownloadUseCase>(),
      settingsRepository: sl<SettingsRepository>(),
      webhookService: sl<WebhookService>(),
    ),
  );

  sl.registerFactory<SettingsBloc>(
    () => SettingsBloc(
      repository: sl<SettingsRepository>(),
      downloadBloc: sl<DownloadBloc>(),
    ),
  );

  sl.registerLazySingleton<RestServerService>(
    () => RestServerService(downloadBloc: sl<DownloadBloc>()),
  );
}
