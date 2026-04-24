// lib/ui/screens/settings_screen.dart
//
// Accessibility & privacy settings. Every control is keyboard/switch/voice
// accessible and labeled for screen readers.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../data/local/hive_storage.dart';
import '../../state/accessibility_notifier.dart';
import '../../state/providers.dart';
import '../widgets/accessible_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(accessibilityPrefsProvider);
    final notifier = ref.read(accessibilityPrefsProvider.notifier);
    final useMock = ref.watch(useMockServicesProvider);

    return AppShell(
      title: AppStrings.settingsTitle,
      showSettings: false,
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.s4),
        children: [
          _SectionHeader(AppStrings.settingsDisplay),
          _SliderTile(
            label: AppStrings.settingsFontSize,
            value: prefs.textScale,
            min: 1.0,
            max: 2.0,
            divisions: 10,
            display: '×${prefs.textScale.toStringAsFixed(1)}',
            onChanged: notifier.setTextScale,
          ),
          _SwitchTile(
            label: AppStrings.settingsHighContrast,
            value: prefs.highContrast,
            onChanged: notifier.setHighContrast,
          ),
          _SwitchTile(
            label: AppStrings.settingsDarkMode,
            value: prefs.darkMode,
            onChanged: notifier.setDarkMode,
          ),
          const SizedBox(height: AppSizes.s5),

          _SectionHeader(AppStrings.settingsSpeech),
          _SliderTile(
            label: AppStrings.settingsTtsSpeed,
            value: prefs.ttsRate,
            min: 0.25,
            max: 1.0,
            divisions: 15,
            display: '${(prefs.ttsRate * 100).round()}%',
            onChanged: (v) {
              notifier.setTtsRate(v);
              ref.read(ttsServiceProvider).setRate(v);
            },
          ),
          _ActionTile(
            label: 'اختبار صوت القارئ',
            icon: Icons.play_arrow_rounded,
            onTap: () => ref.read(ttsServiceProvider).speak(
                  'هذه عينة لصوت القارئ العربي. إذا كان الصوت واضحاً، يمكنك المتابعة.',
                ),
          ),
          const SizedBox(height: AppSizes.s5),

          _SectionHeader('التطوير'),
          _SwitchTile(
            label: 'استخدام بيانات تجريبية (Mock OCR)',
            subtitle: 'يتجاوز OCR الحقيقي ويستخدم أسئلة أحياء نموذجية — مفيد عند التطوير بدون كاميرا.',
            value: useMock,
            onChanged: (v) =>
                ref.read(useMockServicesProvider.notifier).state = v,
          ),
          const SizedBox(height: AppSizes.s5),

          _SectionHeader(AppStrings.settingsPrivacy),
          _ActionTile(
            label: AppStrings.settingsClearData,
            icon: Icons.delete_forever,
            destructive: true,
            onTap: () => _confirmClearAll(context, ref),
          ),
          const SizedBox(height: AppSizes.s5),

          _SectionHeader(AppStrings.settingsAbout),
          Padding(
            padding: const EdgeInsets.all(AppSizes.s3),
            child: Text(
              '${AppStrings.appName} — ${AppStrings.appTagline}\n'
              'الإصدار: 0.1.0 (MVP)\n'
              'يعمل محلياً على جهازك ويحترم خصوصيتك.',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: AppSizes.textMd,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(AppStrings.settingsClearData),
          content: const Text(
              'سيتم حذف جميع الجلسات والإجابات نهائياً. لا يمكن التراجع. متابعة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(AppStrings.answersNo),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(AppStrings.answersYes),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await HiveStorage.sessionsBox().clear();
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s2),
        child: Text(
          text,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: AppSizes.textLg,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  final String label;
  final double value;
  final double min, max;
  final int divisions;
  final String display;
  final ValueChanged<double> onChanged;

  const _SliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.display,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: display,
      slider: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    display,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: AppSizes.textSm,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Text(label, style: const TextStyle(fontSize: AppSizes.textMd)),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              label: display,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      hint: subtitle,
      child: SwitchListTile(
        title: Text(label,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: AppSizes.textMd)),
        subtitle: subtitle != null
            ? Text(subtitle!,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: AppSizes.textSm))
            : null,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;

  const _ActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : null;
    return Semantics(
      button: true,
      label: label,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          label,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: AppSizes.textMd,
            color: color,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
