import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'app/app.dart';
import 'app/di/injector.dart';
import 'data/services/rest_server_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupInjector();
  await GetIt.I<RestServerService>().start();

  runApp(const App());
}
