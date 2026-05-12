import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../data/services/rest_server_service.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../download/download_bloc.dart';
import '../download/download_event.dart' as dl;
import 'settings_event.dart';
import 'settings_state.dart';

/// BLoC настроек — управляет всеми пользовательскими параметрами.
///
/// При изменении maxConcurrent уведомляет [DownloadBloc].
/// При изменении server port/enabled перезапускает REST-сервер.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repository;
  final DownloadBloc _downloadBloc;

  SettingsBloc({
    required SettingsRepository repository,
    required DownloadBloc downloadBloc,
  })  : _repository = repository,
        _downloadBloc = downloadBloc,
        super(const SettingsState()) {
    on<SettingsLoaded>(_onLoaded);
    on<OutputDirChanged>(_onOutputDirChanged);
    on<MaxConcurrentSettingChanged>(_onMaxConcurrentChanged);
    on<ServerPortChanged>(_onServerPortChanged);
    on<ServerEnabledChanged>(_onServerEnabledChanged);
    on<WebhookUrlChanged>(_onWebhookUrlChanged);
    on<WebhookEnabledChanged>(_onWebhookEnabledChanged);
  }

  Future<void> _onLoaded(
    SettingsLoaded event,
    Emitter<SettingsState> emit,
  ) async {
    final outputDir = await _repository.getOutputDir();
    final maxConcurrent = await _repository.getMaxConcurrent();
    final serverPort = await _repository.getServerPort();
    final serverEnabled = await _repository.getServerEnabled();
    final webhookUrl = await _repository.getWebhookUrl();
    final webhookEnabled = await _repository.getWebhookEnabled();

    emit(state.copyWith(
      outputDir: outputDir,
      maxConcurrent: maxConcurrent,
      serverPort: serverPort,
      serverEnabled: serverEnabled,
      webhookUrl: webhookUrl,
      webhookEnabled: webhookEnabled,
      isLoading: false,
    ));

    _downloadBloc.add(dl.MaxConcurrentChanged(maxConcurrent));
  }

  Future<void> _onOutputDirChanged(
    OutputDirChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setOutputDir(event.path);
    emit(state.copyWith(outputDir: event.path));
  }

  Future<void> _onMaxConcurrentChanged(
    MaxConcurrentSettingChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setMaxConcurrent(event.value);
    emit(state.copyWith(maxConcurrent: event.value));
    _downloadBloc.add(dl.MaxConcurrentChanged(event.value));
  }

  Future<void> _onServerPortChanged(
    ServerPortChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setServerPort(event.port);
    emit(state.copyWith(serverPort: event.port));

    final server = GetIt.I<RestServerService>();
    if (state.serverEnabled && server.isRunning) {
      await server.restart(port: event.port);
    }
  }

  Future<void> _onServerEnabledChanged(
    ServerEnabledChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setServerEnabled(event.enabled);
    emit(state.copyWith(serverEnabled: event.enabled));

    final server = GetIt.I<RestServerService>();
    if (event.enabled) {
      if (!server.isRunning) {
        await server.start(port: state.serverPort);
      }
    } else {
      await server.stop();
    }
  }

  Future<void> _onWebhookUrlChanged(
    WebhookUrlChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setWebhookUrl(event.url);
    emit(state.copyWith(webhookUrl: event.url));
  }

  Future<void> _onWebhookEnabledChanged(
    WebhookEnabledChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setWebhookEnabled(event.enabled);
    emit(state.copyWith(webhookEnabled: event.enabled));
  }
}
