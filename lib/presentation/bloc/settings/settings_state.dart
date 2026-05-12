import 'package:equatable/equatable.dart';

import '../../../core/constants/app_constants.dart';

class SettingsState extends Equatable {
  final String? outputDir;
  final int maxConcurrent;
  final bool isLoading;

  const SettingsState({
    this.outputDir,
    this.maxConcurrent = AppConstants.defaultMaxConcurrent,
    this.isLoading = true,
  });

  SettingsState copyWith({
    String? outputDir,
    int? maxConcurrent,
    bool? isLoading,
  }) {
    return SettingsState(
      outputDir: outputDir ?? this.outputDir,
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [outputDir, maxConcurrent, isLoading];
}
