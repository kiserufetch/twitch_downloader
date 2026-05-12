import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/settings/settings_state.dart';

/// Страница настроек: папка, параллельные загрузки, сервер, вебхуки.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<SettingsBloc>()..add(const SettingsLoaded()),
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
                _SectionHeader('Загрузки'),
                _OutputDirTile(outputDir: state.outputDir),
                const SizedBox(height: 16),
                _MaxConcurrentTile(value: state.maxConcurrent),
                const SizedBox(height: 32),
                _SectionHeader('REST-сервер'),
                _ServerToggleTile(
                  enabled: state.serverEnabled,
                  port: state.serverPort,
                ),
                const SizedBox(height: 8),
                _ServerPortTile(port: state.serverPort),
                const SizedBox(height: 32),
                _SectionHeader('Вебхуки'),
                _WebhookToggleTile(enabled: state.webhookEnabled),
                const SizedBox(height: 8),
                _WebhookUrlTile(url: state.webhookUrl),
              ],
            );
          },
        ),
      ),
    );
  }
}

// --------------- Секции ---------------

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

// --- Загрузки ---

class _OutputDirTile extends StatelessWidget {
  final String? outputDir;
  const _OutputDirTile({required this.outputDir});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.folder_outlined),
        title: Text(
          outputDir ?? 'Не выбрана',
          style: const TextStyle(fontSize: 14),
        ),
        trailing: FilledButton.tonal(
          onPressed: () => _pick(context),
          child: const Text('Выбрать'),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final path = await FilePicker.getDirectoryPath(
      dialogTitle: 'Выберите папку для сохранения',
    );
    if (path != null && context.mounted) {
      context.read<SettingsBloc>().add(OutputDirChanged(path));
    }
  }
}

class _MaxConcurrentTile extends StatelessWidget {
  final int value;
  const _MaxConcurrentTile({required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.speed_outlined),
            const SizedBox(width: 16),
            const Expanded(
              child: Text('Макс. параллельных загрузок'),
            ),
            SizedBox(
              width: 160,
              child: Slider(
                value: value.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: value.toString(),
                onChanged: (v) => context
                    .read<SettingsBloc>()
                    .add(MaxConcurrentSettingChanged(v.round())),
              ),
            ),
            SizedBox(
              width: 24,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Сервер ---

class _ServerToggleTile extends StatelessWidget {
  final bool enabled;
  final int port;
  const _ServerToggleTile({required this.enabled, required this.port});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        secondary: Icon(
          enabled ? Icons.dns : Icons.dns_outlined,
          color: enabled
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
        title: const Text('Включён'),
        subtitle: enabled
            ? Text('http://127.0.0.1:$port',
                style: Theme.of(context).textTheme.bodySmall)
            : null,
        value: enabled,
        onChanged: (v) =>
            context.read<SettingsBloc>().add(ServerEnabledChanged(v)),
      ),
    );
  }
}

class _ServerPortTile extends StatefulWidget {
  final int port;
  const _ServerPortTile({required this.port});

  @override
  State<_ServerPortTile> createState() => _ServerPortTileState();
}

class _ServerPortTileState extends State<_ServerPortTile> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.port.toString());
  }

  @override
  void didUpdateWidget(covariant _ServerPortTile old) {
    super.didUpdateWidget(old);
    if (old.port != widget.port) {
      _ctrl.text = widget.port.toString();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final port = int.tryParse(_ctrl.text);
    if (port != null && port >= 1024 && port <= 65535) {
      context.read<SettingsBloc>().add(ServerPortChanged(port));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.numbers_outlined),
        title: SizedBox(
          width: 120,
          child: TextField(
            controller: _ctrl,
            decoration: const InputDecoration(
              labelText: 'Порт',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _submit(),
          ),
        ),
        trailing: FilledButton.tonal(
          onPressed: _submit,
          child: const Text('Применить'),
        ),
      ),
    );
  }
}

// --- Вебхуки ---

class _WebhookToggleTile extends StatelessWidget {
  final bool enabled;
  const _WebhookToggleTile({required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        secondary: Icon(
          enabled ? Icons.webhook : Icons.webhook_outlined,
          color: enabled
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
        title: const Text('Уведомления'),
        subtitle: const Text('POST-запрос при завершении загрузки'),
        value: enabled,
        onChanged: (v) =>
            context.read<SettingsBloc>().add(WebhookEnabledChanged(v)),
      ),
    );
  }
}

class _WebhookUrlTile extends StatefulWidget {
  final String url;
  const _WebhookUrlTile({required this.url});

  @override
  State<_WebhookUrlTile> createState() => _WebhookUrlTileState();
}

class _WebhookUrlTileState extends State<_WebhookUrlTile> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.url);
  }

  @override
  void didUpdateWidget(covariant _WebhookUrlTile old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url && _ctrl.text != widget.url) {
      _ctrl.text = widget.url;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<SettingsBloc>().add(WebhookUrlChanged(_ctrl.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.link_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _ctrl,
                decoration: const InputDecoration(
                  labelText: 'Webhook URL',
                  hintText: 'https://example.com/hook',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: _submit,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }
}
