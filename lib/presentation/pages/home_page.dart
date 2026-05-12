import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../data/services/rest_server_service.dart';
import '../widgets/add_download_form.dart';
import '../widgets/download_list.dart';
import 'settings_page.dart';

/// Главная страница — форма ввода URL + список загрузок.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final server = GetIt.I<RestServerService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Twitch Downloader'),
        centerTitle: false,
        actions: [
          if (server.isRunning)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'REST :${server.currentPort}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Настройки',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: const Column(
        children: [
          AddDownloadForm(),
          Divider(height: 1),
          Expanded(child: DownloadList()),
        ],
      ),
    );
  }
}
