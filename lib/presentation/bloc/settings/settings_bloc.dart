import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/settings_repository.dart';
import '../download/download_bloc.dart';
import '../download/download_event.dart' as dl;
import 'settings_event.dart';
import 'settings_state.dart';

/// BLoC настроек — управляет outputDir и maxConcurrent.
///
/// При изменении maxConcurrent уведомляет [DownloadBloc],
/// чтобы тот мог запустить дополнительные задачи из очереди.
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
  }

  Future<void> _onLoaded(
    SettingsLoaded event,
    Emitter<SettingsState> emit,
  ) async {
    final outputDir = await _repository.getOutputDir();
    final maxConcurrent = await _repository.getMaxConcurrent();

    emit(state.copyWith(
      outputDir: outputDir,
      maxConcurrent: maxConcurrent,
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
}
