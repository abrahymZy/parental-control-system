import 'package:final_project/Models/user.dart';
import 'package:final_project/service/app_startup_screen.dart';
import 'package:final_project/service/route_generator.dart';
import 'package:final_project/service/theme_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'Login.dart';
import 'service/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة قاعدة البيانات للويب
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await ThemeService.init();

  final bool databaseIsEmpty = await User.isEmpty();

  runApp(MyApp(isDatabaseEmpty: databaseIsEmpty));

  if (!databaseIsEmpty) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await SyncService.syncAll();
      SyncService.startPeriodicSync();
    });
  }
}

class MyApp extends StatelessWidget {
  final bool isDatabaseEmpty;

  const MyApp({
    super.key,
    required this.isDatabaseEmpty,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'School Management',
          themeMode: mode,
          theme: ThemeService.lightTheme,
          darkTheme: ThemeService.darkTheme,
          home: isDatabaseEmpty
              ? const AppStartupScreen()
              : const LoginPage(),
          debugShowCheckedModeBanner: false,
          onGenerateRoute: RouteGenerator.generateRoute,
        );
      },
    );
  }
}