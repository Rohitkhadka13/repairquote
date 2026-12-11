import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'core/di/injection.dart';

/// Initializes configuration, dependencies, and the widget tree.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  await configureDependencies(config: config);

  runApp(const RepairQuoteApp());
}
