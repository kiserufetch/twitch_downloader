import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../presentation/bloc/download/download_bloc.dart';
import '../presentation/pages/home_page.dart';

/// Корневой виджет приложения.
///
/// Предоставляет [DownloadBloc] (синглтон из GetIt) через [BlocProvider.value],
/// чтобы REST-сервер и UI разделяли одну очередь загрузок.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.I<DownloadBloc>(),
      child: MaterialApp(
        title: 'Twitch Downloader',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
