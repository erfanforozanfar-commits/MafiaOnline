import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/mafia_app.dart';
import 'core/backend/backend_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendBootstrap.initialize();
  runApp(const ProviderScope(child: MafiaOnlineApp()));
}
