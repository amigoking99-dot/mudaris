// lib/ui/screens/export_screen.dart
//
// Export the current session as PDF or TXT and optionally share via the
// platform share sheet. The PDF export uses NotoNaskhArabic embedded in the
// document — see ExportService for details.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/logger.dart';
import '../../services/export/export_service.dart';
import '../../state/providers.dart';
import '../../state/session_notifier.dart';
import '../widgets/accessible_widgets.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportFormat _format = ExportFormat.pdf;
  bool _busy = false;
  File? _lastExport;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionNotifierProvider).session;

    if (session == null) {
      return const AppShell(
        title: AppStrings.exportTitle,
        child: Center(child: Text('لا توجد جلسة نشطة')),
      );
    }

    return AppShell(
      title: AppStrings.exportTitle,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              session.title,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: AppSizes.textLg,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.s2),
            Text(
              'عدد الأسئلة: ${session.questions.length} | الإجابات: ${session.answeredCount}',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: AppSizes.textMd),
            ),
            const Divider(height: AppSizes.s6),
            const Text(
              'اختر صيغة التصدير:',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: AppSizes.textMd,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSizes.s3),
            _FormatRadio(
              label: AppStrings.exportAsPdf,
              value: ExportFormat.pdf,
              groupValue: _format,
              onChanged: (v) => setState(() => _format = v),
            ),
            _FormatRadio(
              label: AppStrings.exportAsTxt,
              value: ExportFormat.txt,
              groupValue: _format,
              onChanged: (v) => setState(() => _format = v),
            ),
            const Spacer(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s3),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: AppSizes.textMd,
                    ),
                  ),
                ),
              ),
            if (_lastExport != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.s3),
                child: Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: AppSizes.s2),
                      Expanded(
                        child: Text(
                          '${AppStrings.exportDone}\n${_lastExport!.path}',
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontSize: AppSizes.textSm),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            LargeActionButton(
              icon: _busy ? Icons.hourglass_empty : Icons.download,
              label: _busy ? 'جاري التصدير…' : 'تصدير',
              onPressed: _busy ? () {} : _doExport,
            ),
            if (_lastExport != null) ...[
              const SizedBox(height: AppSizes.s3),
              LargeActionButton(
                icon: Icons.share,
                label: AppStrings.exportShare,
                isPrimary: false,
                onPressed: _shareLast,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _doExport() async {
    final session = ref.read(sessionNotifierProvider).session;
    if (session == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await ref.read(exportServiceProvider).export(
            session: session,
            format: _format,
          );
      setState(() => _lastExport = file);
      SemanticsService.announce(AppStrings.exportDone, TextDirection.rtl);
    } catch (e, st) {
      appLogger.e('Export failed', error: e, stackTrace: st);
      setState(() => _error = 'فشل التصدير: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareLast() async {
    final f = _lastExport;
    if (f == null) return;
    await Share.shareXFiles([XFile(f.path)], text: 'إجاباتي - مُدَرِّس');
  }
}

class _FormatRadio extends StatelessWidget {
  final String label;
  final ExportFormat value;
  final ExportFormat groupValue;
  final ValueChanged<ExportFormat> onChanged;

  const _FormatRadio({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.s3),
          margin: const EdgeInsets.only(bottom: AppSizes.s2),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSizes.s3),
              Text(label, style: const TextStyle(fontSize: AppSizes.textMd)),
            ],
          ),
        ),
      ),
    );
  }
}
