import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/download/download_bloc.dart';
import '../bloc/download/download_state.dart';
import 'download_list_item.dart';

/// Реактивный список загрузок (BlocBuilder).
class DownloadList extends StatelessWidget {
  const DownloadList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DownloadBloc, DownloadState>(
      builder: (context, state) {
        if (state.tasks.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_done_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Нет загрузок',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Вставьте Twitch URL выше или отправьте POST на /api/downloads',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: state.tasks.length,
          padding: const EdgeInsets.only(bottom: 16),
          itemBuilder: (context, index) {
            final task = state.tasks[state.tasks.length - 1 - index];
            return DownloadListItem(task: task);
          },
        );
      },
    );
  }
}
