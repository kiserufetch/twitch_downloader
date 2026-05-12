import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'app/app.dart';
import 'app/di/injector.dart';
import 'data/services/rest_server_service.dart';
import 'domain/repositories/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupInjector();

  final settings = GetIt.I<SettingsRepository>();
  final serverEnabled = await settings.getServerEnabled();
  if (serverEnabled) {
    final port = await settings.getServerPort();
    await GetIt.I<RestServerService>().start(port: port);
  }

  runApp(const App());
}
