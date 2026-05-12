import 'package:equatable/equatable.dart';

import '../../../core/constants/app_constants.dart';

class SettingsState extends Equatable {
  final String? outputDir;
  final int maxConcurrent;
  final int serverPort;
  final bool serverEnabled;
  final String webhookUrl;
  final bool webhookEnabled;
  final bool isLoading;

  const SettingsState({
    this.outputDir,
    this.maxConcurrent = AppConstants.defaultMaxConcurrent,
    this.serverPort = AppConstants.defaultServerPort,
    this.serverEnabled = true,
    this.webhookUrl = '',
    this.webhookEnabled = false,
    this.isLoading = true,
  });

  SettingsState copyWith({
    String? outputDir,
    int? maxConcurrent,
    int? serverPort,
    bool? serverEnabled,
    String? webhookUrl,
    bool? webhookEnabled,
    bool? isLoading,
  }) {
    return SettingsState(
      outputDir: outputDir ?? this.outputDir,
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
      serverPort: serverPort ?? this.serverPort,
      serverEnabled: serverEnabled ?? this.serverEnabled,
      webhookUrl: webhookUrl ?? this.webhookUrl,
      webhookEnabled: webhookEnabled ?? this.webhookEnabled,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        outputDir,
        maxConcurrent,
        serverPort,
        serverEnabled,
        webhookUrl,
        webhookEnabled,
        isLoading,
      ];
}
