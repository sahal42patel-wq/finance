import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/strings.dart';
import 'features/auth/login_screen.dart';
import 'core/init/db_init.dart';
import 'core/theme/theme_controller.dart';
import 'core/services/encryption_service.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:developer' as developer;

import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await dotenv.load(fileName: ".env");
      initializeDatabase();

      // Force Init Encryption Service to check Key persistence
      try {
        await EncryptionService.instance.init();
        developer.log(
          "EncryptionService initialized successfully.",
          name: "MAIN",
        );
      } catch (e) {
        developer.log("EncryptionService Failed", name: "MAIN", error: e);
      }

      // Initialize Firebase (Safe Mode)
      try {
        await Firebase.initializeApp();

        // Pass all uncaught errors from the framework to Crashlytics.
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
      } catch (e) {
        developer.log(
          "Firebase Init Failed (likely missing google-services.json)",
          name: "MAIN",
          error: e,
        );
      }

      runApp(const ProviderScope(child: MyApp()));
    },
    (error, stack) {
      try {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      } catch (_) {
        developer.log(
          "Crashlytics failed to record error",
          name: "MAIN",
          error: error,
        );
      }
    },
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const LoginScreen(),
    );
  }
}
