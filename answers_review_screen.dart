// lib/ui/screens/answers_review_screen.dart
//
// Browse every question + its (possibly empty) answer. Each row supports:
//   - Listen   → TTS reads the answer back (or question if no answer)
//   - Edit     → inline text-field edit (keyboard/voice both valid)
//   - Delete   → with voice-confirmable dialog
//
// The "بدء التصدير" CTA is active only if at least one answer exists.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../data/models/models.dart';
import '../../state/providers.dart';
import '../../state/session_notifier.dart';
import '../widgets/accessible_widgets.dart';

class AnswersReviewScreen extends ConsumerWidget {
  const AnswersReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionNotifierProvider).session;
    final tts = ref.read(ttsServiceProvider);

    if (session == null) {
      return const AppShell(
        title: AppStrings.answersTitle,
        child: Center(child: Text(AppStrings.answersEmpty)),
      );
    }

    final answered = session.questions.where((q) => q.answer?.isFinal == true).length;

    return AppShell(
      title: AppStrings.answersTitle,
      child: Column(
        children: [
          // Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSizes.s4),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Semantics(
              liveRegion: true,
              child: Text(
                'أجبت عن $answered من ${session.questions.length}',
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: AppSizes.textMd),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSizes.s3),
              itemCount: session.questions.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s2),
              itemBuilder: (_, i) => _AnswerRow(
                question: session.questions[i],
                onListen: () {
                  final a = session.questions[i].answer;
                  final text = (a?.text.isNotEmpty == true)
                      ? 'الإجابة: ${a!.text}'
                      : 'السؤال: ${session.questions[i].displayText}';
                  tts.speak(text);
                },
                onEdit: () => _editAnswer(context, ref, session.questions[i]),
                onDelete: () => _confirmDelete(context, ref, session.questions[i]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.s4),
            child: LargeActionButton(
              icon: Icons.ios_share,
              label: AppStrings.exportTitle,
              onPressed: answered == 0
                  ? () {} // disabled visually below
                  : () => context.push(AppRoutes.export_),
              color: answered == 0
                  ? Theme.of(context).disabledColor
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editAnswer(
      BuildContext context, WidgetRef ref, Question q) async {
    final controller = TextEditingController(text: q.answer?.text ?? '');
    final newText = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تعديل إجابة السؤال ${q.index}'),
          content: TextField(
            controller: controller,
            maxLines: 8,
            autofocus: true,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    if (newText == null) return;
    await ref.read(sessionNotifierProvider.notifier).commitAnswer(
          questionId: q.id,
          text: newText,
          sttConfidence: 1.0, // manual edit → treat as 100% confident
        );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Question q) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(AppStrings.answersDelete),
          content: const Text(AppStrings.answersDeleteConfirm),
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
      await ref.read(sessionNotifierProvider.notifier).deleteAnswer(q.id);
    }
  }
}

class _AnswerRow extends StatelessWidget {
  final Question question;
  final VoidCallback onListen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnswerRow({
    required this.question,
    required this.onListen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasAnswer = question.answer?.isFinal == true &&
        question.answer!.text.trim().isNotEmpty;
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: hasAnswer
          ? 'السؤال ${question.index}، تمت الإجابة. ${question.answer!.text}'
          : 'السؤال ${question.index}، بدون إجابة.',
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s4),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: hasAnswer ? AppColors.success : scheme.outlineVariant,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  hasAnswer ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: hasAnswer ? AppColors.success : scheme.onSurfaceVariant,
                ),
                Text(
                  'السؤال ${question.index}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppSizes.textMd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.s2),
            Text(
              question.displayText,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: AppSizes.textSm,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Divider(height: AppSizes.s5),
            Text(
              hasAnswer ? question.answer!.text : 'لم تُسجّل إجابة بعد',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: AppSizes.textMd,
                height: 1.5,
                color: hasAnswer ? null : Colors.grey,
              ),
            ),
            const SizedBox(height: AppSizes.s2),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: hasAnswer ? onDelete : null,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text(AppStrings.answersDelete),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 20),
                  label: const Text(AppStrings.answersEdit),
                ),
                TextButton.icon(
                  onPressed: onListen,
                  icon: const Icon(Icons.volume_up, size: 20),
                  label: const Text(AppStrings.answersListen),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
