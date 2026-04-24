// lib/ui/screens/reader_screen.dart
//
// The Reader Screen is the heart of the app.
//
// It orchestrates three state streams:
//   1. sessionNotifierProvider  → current Session + list of questions
//   2. readerNotifierProvider   → ReaderPhase state machine
//        (idle → speaking → awaitingAnswer → listening → saved)
//   3. ttsServiceProvider       → live TTS state for the progress ring
//
// The student can drive the whole screen entirely by voice:
//   - "ابدأ الإجابة"     → mic opens
//   - "احفظ الإجابة"     → save dictated text
//   - "السؤال التالي"    → advance + auto-read
//   - "أعد"              → re-read current question
//   - "امسح آخر جملة"    → delete last sentence of partial
//
// Every state change also emits a SemanticsService announcement so screen
// readers (TalkBack/VoiceOver) stay in sync with what the app is doing.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../state/providers.dart';
import '../../state/session_notifier.dart';
import '../widgets/accessible_widgets.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  bool _initialReadKickedOff = false;

  @override
  void initState() {
    super.initState();
    // Defer STT init + initial read until the frame settles so any
    // permission dialog doesn't race with widget building.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      SemanticsService.announce(
        AppStrings.a11yOpenedReader,
        TextDirection.rtl,
      );
      final stt = ref.read(sttServiceProvider);
      await stt.init();
      if (!mounted) return;
      if (!_initialReadKickedOff) {
        _initialReadKickedOff = true;
        ref.read(readerNotifierProvider.notifier).readCurrent();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionNotifierProvider);
    final readerState = ref.watch(readerNotifierProvider);
    final reader = ref.read(readerNotifierProvider.notifier);

    // Announce phase transitions to screen reader.
    ref.listen(readerNotifierProvider, (prev, next) {
      if (prev?.phase != next.phase) {
        final msg = _phaseAnnouncement(next.phase);
        if (msg != null) SemanticsService.announce(msg, TextDirection.rtl);
      }
    });

    final session = sessionState.session;
    if (session == null || session.questions.isEmpty) {
      return AppShell(
        title: AppStrings.readerTitle,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.s5),
            child: Text(
              AppStrings.ocrNoQuestions,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: AppSizes.textLg),
            ),
          ),
        ),
      );
    }

    final idx = readerState.currentIndex.clamp(0, session.questions.length - 1);
    final q = session.questions[idx];
    final isListening = readerState.phase == ReaderPhase.listening;
    final isSpeaking = readerState.phase == ReaderPhase.speaking;

    return AppShell(
      title: '${AppStrings.readerQuestionNumber} ${q.index} / ${session.questions.length}',
      actions: [
        AccessibleIconButton(
          icon: Icons.list_alt,
          label: AppStrings.answersTitle,
          onPressed: () => context.push(AppRoutes.answers),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Question card ---
            Expanded(
              flex: 3,
              child: _QuestionCard(
                questionNumber: q.index,
                totalQuestions: session.questions.length,
                questionText: q.displayText,
                isSpeaking: isSpeaking,
                lowConfidence: q.ocrConfidence < 0.75,
              ),
            ),

            const SizedBox(height: AppSizes.s4),

            // --- Partial answer area (shown while listening or after save) ---
            Expanded(
              flex: 2,
              child: _PartialAnswerCard(
                isListening: isListening,
                partial: readerState.partialAnswer,
                savedAnswer: q.answer?.text,
                errorMessage: readerState.errorMessage,
              ),
            ),

            const SizedBox(height: AppSizes.s4),

            // --- Controls ---
            _ReaderControls(
              phase: readerState.phase,
              hasPrev: idx > 0,
              hasNext: idx < session.questions.length - 1,
              onRepeat: reader.repeat,
              onPrev: reader.previous,
              onNext: reader.next,
              onStartAnswer: () {
                HapticFeedback.mediumImpact();
                reader.startAnswer();
              },
              onStopAnswer: reader.stopAnswer,
              onSaveAnswer: reader.saveAnswer,
              onDeleteLast: reader.deleteLast,
            ),
          ],
        ),
      ),
    );
  }

  String? _phaseAnnouncement(ReaderPhase p) {
    switch (p) {
      case ReaderPhase.speaking:        return AppStrings.readerSpeaking;
      case ReaderPhase.listening:       return AppStrings.a11yListeningStarted;
      case ReaderPhase.awaitingAnswer:  return null; // quiet, reduces noise
      case ReaderPhase.saved:           return AppStrings.a11yAnswerSaved;
      case ReaderPhase.error:           return AppStrings.errGeneric;
      case ReaderPhase.idle:            return null;
    }
  }
}

// --- Question card widget ---------------------------------------------------

class _QuestionCard extends StatelessWidget {
  final int questionNumber;
  final int totalQuestions;
  final String questionText;
  final bool isSpeaking;
  final bool lowConfidence;

  const _QuestionCard({
    required this.questionNumber,
    required this.totalQuestions,
    required this.questionText,
    required this.isSpeaking,
    required this.lowConfidence,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: '${AppStrings.readerQuestionNumber} $questionNumber. $questionText',
      child: Container(
        padding: const EdgeInsets.all(AppSizes.s5),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isSpeaking ? AppColors.focusOutline : scheme.outlineVariant,
            width: isSpeaking ? AppSizes.focusOutlineWidth : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (lowConfidence)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.s3,
                      vertical: AppSizes.s1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lowConfidence.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: const Text(
                      AppStrings.ocrLowConfidence,
                      style: TextStyle(
                        color: AppColors.lowConfidence,
                        fontSize: AppSizes.textSm,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                if (isSpeaking)
                  Row(
                    children: const [
                      Icon(Icons.volume_up, size: 24, color: AppColors.focusOutline),
                      SizedBox(width: AppSizes.s1),
                      Text(
                        AppStrings.readerSpeaking,
                        style: TextStyle(
                          color: AppColors.focusOutline,
                          fontWeight: FontWeight.bold,
                          fontSize: AppSizes.textSm,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.s3),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  questionText,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: AppSizes.textQuestion,
                    height: 1.7,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Partial answer card ----------------------------------------------------

class _PartialAnswerCard extends StatelessWidget {
  final bool isListening;
  final String partial;
  final String? savedAnswer;
  final String? errorMessage;

  const _PartialAnswerCard({
    required this.isListening,
    required this.partial,
    required this.savedAnswer,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showPartial = isListening || partial.isNotEmpty;
    final body = errorMessage ??
        (showPartial
            ? (partial.isEmpty ? AppStrings.readerListening : partial)
            : (savedAnswer ?? 'لم تُسجّل إجابة بعد'));

    final color = errorMessage != null
        ? AppColors.error
        : (isListening ? AppColors.recording : scheme.onSurfaceVariant);

    return Semantics(
      liveRegion: true,
      label: isListening
          ? '${AppStrings.readerListening} ${partial.isEmpty ? "" : partial}'
          : (savedAnswer != null ? 'الإجابة المحفوظة: $savedAnswer' : 'لم تُسجّل إجابة'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSizes.s4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isListening ? AppColors.recording : scheme.outlineVariant,
            width: isListening ? AppSizes.focusOutlineWidth : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Icon(
                  isListening ? Icons.mic : Icons.chat_bubble_outline,
                  size: 20,
                  color: color,
                ),
                const SizedBox(width: AppSizes.s2),
                Text(
                  isListening ? AppStrings.readerListening : 'الإجابة',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: AppSizes.textMd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.s2),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  body,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: AppSizes.textMd,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Control bar ------------------------------------------------------------

class _ReaderControls extends StatelessWidget {
  final ReaderPhase phase;
  final bool hasPrev;
  final bool hasNext;
  final VoidCallback onRepeat;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onStartAnswer;
  final VoidCallback onStopAnswer;
  final VoidCallback onSaveAnswer;
  final VoidCallback onDeleteLast;

  const _ReaderControls({
    required this.phase,
    required this.hasPrev,
    required this.hasNext,
    required this.onRepeat,
    required this.onPrev,
    required this.onNext,
    required this.onStartAnswer,
    required this.onStopAnswer,
    required this.onSaveAnswer,
    required this.onDeleteLast,
  });

  @override
  Widget build(BuildContext context) {
    final listening = phase == ReaderPhase.listening;

    return Column(
      children: [
        // Primary row: large mic / save
        if (!listening)
          LargeActionButton(
            icon: Icons.mic,
            label: AppStrings.readerStartAnswer,
            hint: 'اضغط لبدء تسجيل الإجابة بالصوت',
            color: AppColors.recording,
            onPressed: onStartAnswer,
          )
        else
          LargeActionButton(
            icon: Icons.save,
            label: AppStrings.readerSaveAnswer,
            hint: 'اضغط لحفظ الإجابة التي قلتها',
            color: AppColors.success,
            onPressed: onSaveAnswer,
          ),

        const SizedBox(height: AppSizes.s3),

        // Secondary row: navigation + repeat + stop/delete
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AccessibleIconButton(
              icon: Icons.arrow_forward, // RTL: "forward" visually = previous index
              label: AppStrings.readerPrev,
              onPressed: hasPrev ? onPrev : null,
              size: 64,
            ),
            AccessibleIconButton(
              icon: Icons.replay,
              label: AppStrings.readerRepeat,
              onPressed: onRepeat,
              size: 64,
            ),
            if (listening)
              AccessibleIconButton(
                icon: Icons.backspace_outlined,
                label: 'امسح آخر جملة',
                onPressed: onDeleteLast,
                size: 64,
              )
            else
              AccessibleIconButton(
                icon: Icons.stop_circle_outlined,
                label: AppStrings.readerStopAnswer,
                onPressed: phase == ReaderPhase.speaking ? onStopAnswer : null,
                size: 64,
              ),
            AccessibleIconButton(
              icon: Icons.arrow_back, // RTL: "back" visually = next index
              label: AppStrings.readerNext,
              onPressed: hasNext ? onNext : null,
              size: 64,
            ),
          ],
        ),
      ],
    );
  }
}
