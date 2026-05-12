import 'package:equatable/equatable.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Загрузка настроек при инициализации.
class SettingsLoaded extends SettingsEvent {
  const SettingsLoaded();
}

/// Изменение директории сохранения.
class OutputDirChanged extends SettingsEvent {
  final String path;
  const OutputDirChanged(this.path);

  @override
  List<Object?> get props => [path];
}

/// Изменение лимита параллельных загрузок.
class MaxConcurrentSettingChanged extends SettingsEvent {
  final int value;
  const MaxConcurrentSettingChanged(this.value);

  @override
  List<Object?> get props => [value];
}
