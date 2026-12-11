import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/database/digimama_database.dart';
import 'core/notifications/local_reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF63C89F),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await DigiMamaDatabase.instance.initialize();
  await LocalReminderService().initialize();

  runApp(
    const ProviderScope(
      child: DigiMamaApp(),
    ),
  );
}
