import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../widgets/add_download_form.dart';
import '../widgets/download_list.dart';
import 'settings_page.dart';

/// Главная страница — форма ввода URL + список загрузок.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Twitch Downloader'),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              'REST :${AppConstants.serverPort}',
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
