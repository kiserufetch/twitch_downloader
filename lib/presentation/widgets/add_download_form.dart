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

  void _submit() {
    final url = _controller.text.trim();
    if (url.isEmpty) return;

    context.read<DownloadBloc>().add(DownloadUrlSubmitted(url: url));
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
      padding: const EdgeInsets.all(16),
      child: Row(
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
    );
  }
}
