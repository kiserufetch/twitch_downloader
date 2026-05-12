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

/// Изменение порта REST-сервера.
class ServerPortChanged extends SettingsEvent {
  final int port;
  const ServerPortChanged(this.port);

  @override
  List<Object?> get props => [port];
}

/// Включение/выключение REST-сервера.
class ServerEnabledChanged extends SettingsEvent {
  final bool enabled;
  const ServerEnabledChanged(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

/// Изменение URL вебхука.
class WebhookUrlChanged extends SettingsEvent {
  final String url;
  const WebhookUrlChanged(this.url);

  @override
  List<Object?> get props => [url];
}

/// Включение/выключение вебхуков.
class WebhookEnabledChanged extends SettingsEvent {
  final bool enabled;
  const WebhookEnabledChanged(this.enabled);

  @override
  List<Object?> get props => [enabled];
}
