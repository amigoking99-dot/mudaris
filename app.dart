// lib/app.dart
//
// The MaterialApp.router root. Watches accessibilityPrefsProvider so theme
// toggles (dark mode, high contrast, text scaling) apply live without a
// hot restart.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'state/accessibility_notifier.dart';

class MudarisApp extends ConsumerWidget {
  const MudarisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(accessibilityPrefsProvider);

    final themeMode = prefs.darkMode ? ThemeMode.dark : ThemeMode.light;
    final lightTheme = AppTheme.light(highContrast: prefs.highContrast);
    final darkTheme = AppTheme.dark(highContrast: prefs.highContrast);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,

      // --- Localization / RTL ---
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('ar', 'IQ'),
        Locale('ar', 'EG'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Apply persisted text-scale on top of the system setting.
        // Using MediaQuery so we don't override user choices entirely —
        // we multiply, up to a sensible ceiling.
        final mq = MediaQuery.of(context);
        final effectiveScaler = mq.textScaler.scale(1.0) * prefs.textScale;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(effectiveScaler.clamp(1.0, 2.5)),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },

      routerConfig: appRouter,
    );
  }
}
