// lib/ui/screens/ocr_review_screen.dart
//
// After OCR + segmentation, the user lands here to verify the extracted
// questions. Low-confidence items are marked with a badge; each row is
// editable via a long-press or the pencil button; the primary action is
// "بدء القراءة" which navigates to the Reader.
//
// Accessibility notes:
//   - Each ListTile is a semantic group with role=button (tap = edit).
//   - The confidence badge is read aloud as "جودة منخفضة" so a blind user
//     knows which questions to double-check.
//   - Large primary button is always reachable at the bottom.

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

class OcrReviewScreen extends ConsumerWidget {
  const OcrReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState = ref.watch(sessionNotifierProvider);
    final session = sessionState.session;

    return AppShell(
      title: AppStrings.ocrReviewTitle,
      child: session == null || session.questions.isEmpty
          ? const _EmptyOcrState()
          : _ReviewBody(session: session),
    );
  }
}

class _EmptyOcrState extends StatelessWidget {
  const _EmptyOcrState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded,
                size: 64, color: AppColors.lowConfidence),
            const SizedBox(height: AppSizes.s4),
            const Text(
              AppStrings.ocrNoQuestions,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: AppSizes.textLg),
            ),
            const SizedBox(height: AppSizes.s5),
            LargeActionButton(
              icon: Icons.replay,
              label: AppStrings.captureRetry,
              onPressed: () => context.go(AppRoutes.capture),
              isPrimary: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewBody extends ConsumerWidget {
  final Session session;
  const _ReviewBody({required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowConfCount =
        session.questions.where((q) => q.ocrConfidence < 0.75).length;

    return Column(
      children: [
        // Summary banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.s4),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Semantics(
            liveRegion: true,
            child: Text(
              'تم التعرف على ${session.questions.length} سؤال'
              '${lowConfCount > 0 ? ' — $lowConfCount منها تحتاج مراجعة' : ''}.',
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: AppSizes.textMd),
            ),
          ),
        ),

        // Question list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSizes.s3),
            itemCount: session.questions.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s2),
            itemBuilder: (context, i) => _QuestionRow(
              question: session.questions[i],
              onEdit: () => _editQuestion(context, ref, i),
            ),
          ),
        ),

        // Primary CTA
        Padding(
          padding: const EdgeInsets.all(AppSizes.s4),
          child: LargeActionButton(
            icon: Icons.play_arrow_rounded,
            label: AppStrings.ocrProceed,
            hint: 'ابدأ قراءة الأسئلة بصوت مسموع',
            onPressed: () => context.push(AppRoutes.reader),
          ),
        ),
      ],
    );
  }

  Future<void> _editQuestion(
      BuildContext context, WidgetRef ref, int index) async {
    final q = session.questions[index];
    final controller = TextEditingController(text: q.displayText);
    final newText = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تعديل السؤال ${q.index}'),
          content: TextField(
            controller: controller,
            maxLines: 6,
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
    if (newText == null || newText.isEmpty) return;
    // Direct mutation is safe because Question extends HiveObject — save below.
    q.displayText = newText;
    q.needsReview = false;
    q.ocrConfidence = 1.0;
    await q.save();
    // Re-open session to trigger Riverpod refresh.
    // ignore: use_build_context_synchronously
    await ref.read(sessionNotifierProvider.notifier).openById(session.id);
  }
}

class _QuestionRow extends StatelessWidget {
  final Question question;
  final VoidCallback onEdit;

  const _QuestionRow({required this.question, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final low = question.ocrConfidence < 0.75;
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label:
          '${AppStrings.readerQuestionNumber} ${question.index}. ${question.displayText}'
          '${low ? ". ${AppStrings.ocrLowConfidence}" : ""}',
      hint: 'اضغط للتعديل',
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.s4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: low ? AppColors.lowConfidence : scheme.outlineVariant,
                width: low ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (low)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.s2,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lowConfidence,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: const Text(
                          AppStrings.ocrLowConfidence,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: AppSizes.textXs,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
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
                    fontSize: AppSizes.textMd,
                    height: 1.5,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSizes.s2),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text(AppStrings.ocrEdit),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
