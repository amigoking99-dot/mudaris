// lib/main.dart
//
// Application entry point.
//
// Order of initialization:
//   1. Flutter binding (must be first before any async work).
//   2. Hive encrypted storage (AES key from flutter_secure_storage).
//   3. runApp with a ProviderScope so the entire widget tree has access
//      to Riverpod providers.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/utils/logger.dart';
import 'data/local/hive_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — simplifies the accessibility layout and avoids
  // landscape-related TTS re-trigger bugs on some devices.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  try {
    await HiveStorage.init();
  } catch (e, st) {
    appLogger.e('Hive init failed', error: e, stackTrace: st);
    // Proceed anyway — the UI will surface an error on first box access.
  }

  runApp(const ProviderScope(child: MudarisApp()));
}
