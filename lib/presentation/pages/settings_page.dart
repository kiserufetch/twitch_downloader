import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';

/// Страница настроек — выбор папки сохранения и лимит параллельных загрузок.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<SettingsBloc>()..add(const SettingsLoaded()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Настройки')),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // --- Папка сохранения ---
                Text(
                  'Папка сохранения',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(
                      state.outputDir ?? 'Не выбрана',
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () => _pickDirectory(context),
                      child: const Text('Выбрать'),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // --- Параллельные загрузки ---
                Text(
                  'Макс. параллельных загрузок',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.speed_outlined),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Slider(
                            value: state.maxConcurrent.toDouble(),
                            min: 1,
                            max: 5,
                            divisions: 4,
                            label: state.maxConcurrent.toString(),
                            onChanged: (v) {
                              context.read<SettingsBloc>().add(
                                    MaxConcurrentSettingChanged(v.round()),
                                  );
                            },
                          ),
                        ),
                        SizedBox(
                          width: 32,
                          child: Text(
                            '${state.maxConcurrent}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickDirectory(BuildContext context) async {
    final path = await FilePicker.getDirectoryPath(
      dialogTitle: 'Выберите папку для сохранения',
    );
    if (path != null && context.mounted) {
      context.read<SettingsBloc>().add(OutputDirChanged(path));
    }
  }
}
