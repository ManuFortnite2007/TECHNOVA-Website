import 'package:flutter/material.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.open();
  final themeController = ThemeController(database: database);
  await themeController.load();

  runApp(
    GymCoreApp(
      database: database,
      themeController: themeController,
    ),
  );
}
