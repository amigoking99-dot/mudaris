// lib/ui/screens/welcome_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../state/providers.dart';
import '../widgets/accessible_widgets.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      SemanticsService.announce(AppStrings.welcomeBody, TextDirection.rtl);
      // Auto-read once on entry so a blind user hears context immediately.
      final tts = ref.read(ttsServiceProvider);
      await tts.speak(
        '${AppStrings.welcomeTitle}. ${AppStrings.welcomeBody}',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: AppStrings.appName,
      showSettings: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.s5),
            Semantics(
              header: true,
              child: Text(
                AppStrings.welcomeTitle,
                style: Theme.of(context).textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSizes.s3),
            Text(
              AppStrings.appTagline,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.s7),
            Text(
              AppStrings.welcomeBody,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            LargeActionButton(
              icon: Icons.play_arrow,
              label: AppStrings.welcomeStart,
              hint: 'الانتقال إلى الشاشة الرئيسية',
              onPressed: () => context.go(AppRoutes.home),
            ),
            const SizedBox(height: AppSizes.s3),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text(AppStrings.welcomeSkip),
            ),
          ],
        ),
      ),
    );
  }
}
