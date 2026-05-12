import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/download/download_bloc.dart';
import '../bloc/download/download_event.dart';

/// Форма ввода URL и добавления загрузки в очередь.
class AddDownloadForm extends StatefulWidget {
  const AddDownloadForm({super.key});

  @override
  State<AddDownloadForm> createState() => _AddDownloadFormState();
}

class _AddDownloadFormState extends State<AddDownloadForm> {
  final _controller = TextEditingController();
  bool _chatOnly = false;

  void _submit() {
    final url = _controller.text.trim();
    if (url.isEmpty) return;

    context.read<DownloadBloc>().add(
          DownloadUrlSubmitted(url: url, chatOnly: _chatOnly),
        );
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'https://twitch.tv/videos/...',
                    labelText: 'Twitch URL',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.link),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.download),
                label: const Text('Добавить'),
              ),
            ],
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Только чат (JSON), без видео'),
            subtitle: const Text(
              'Для отладки TwitchDownloaderCLI; файл рядом с обычным расположением чата',
              style: TextStyle(fontSize: 12),
            ),
            value: _chatOnly,
            onChanged: (v) => setState(() => _chatOnly = v ?? false),
          ),
        ],
      ),
    );
  }
}
