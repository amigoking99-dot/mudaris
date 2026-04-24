// lib/services/stt/voice_command_dispatcher.dart
//
// Turns a partial STT transcript into either a Command or "keep listening".
//
// The dispatcher is deliberately conservative: it requires the command phrase
// to occupy (approximately) the WHOLE transcript of the current utterance,
// not just appear inside it — otherwise "امسح" inside an answer like "لا
// يمكن أن أمسح اللوحة" would trigger a destructive delete. Commands are
// matched against the normalized form (no diacritics, unified hamza/ya) so
// users don't have to enunciate perfectly.

import '../../core/constants/app_strings.dart';
import '../../core/utils/arabic_text_utils.dart';

enum VoiceIntent {
  startAnswer,
  stop,
  saveAnswer,
  deleteLast,
  repeat,
  next,
  previous,
  none,
}

class VoiceCommandDispatcher {
  /// Try to map a (possibly partial) transcript onto a command. Returns
  /// `VoiceIntent.none` if the transcript looks like answer content rather
  /// than a command.
  VoiceIntent classify(String transcript) {
    final t = ArabicTextUtils.normalizeForMatching(transcript);
    if (t.isEmpty) return VoiceIntent.none;

    // Require the transcript to be short (≤ 5 words) for it to count as a
    // command. Longer utterances are treated as dictated content.
    if (t.split(' ').length > 5) return VoiceIntent.none;

    if (_matchesAny(t, AppStrings.cmdStartAnswer)) return VoiceIntent.startAnswer;
    if (_matchesAny(t, AppStrings.cmdStop))        return VoiceIntent.stop;
    if (_matchesAny(t, AppStrings.cmdSaveAnswer))  return VoiceIntent.saveAnswer;
    if (_matchesAny(t, AppStrings.cmdDeleteLast))  return VoiceIntent.deleteLast;
    if (_matchesAny(t, AppStrings.cmdRepeat))      return VoiceIntent.repeat;
    if (_matchesAny(t, AppStrings.cmdNext))        return VoiceIntent.next;
    if (_matchesAny(t, AppStrings.cmdPrev))        return VoiceIntent.previous;

    return VoiceIntent.none;
  }

  bool _matchesAny(String normalized, List<String> phrases) {
    for (final phrase in phrases) {
      final np = ArabicTextUtils.normalizeForMatching(phrase);
      if (normalized == np) return true;
      // Also accept "starts with" for partial results.
      if (normalized.startsWith('$np ') || normalized.endsWith(' $np')) return true;
    }
    return false;
  }

  /// Replace spoken punctuation tokens (نقطة، فاصلة ...) with glyphs.
  /// Idempotent: running it twice is safe.
  String applyPunctuation(String text) {
    var out = text;
    AppStrings.punctuationMap.forEach((spoken, glyph) {
      // Match as a standalone word, surrounded by whitespace or string ends.
      final re = RegExp(
        r'(^|\s)' + RegExp.escape(spoken) + r'(\s|$)',
      );
      out = out.replaceAllMapped(
        re,
        (m) => '${m.group(1) ?? ''}$glyph${m.group(2) ?? ''}',
      );
    });
    // Collapse redundant spaces around punctuation.
    out = out
        .replaceAll(RegExp(r'\s+([.،؛؟!])'), r'$1')
        .replaceAll(RegExp(r'([.،؛؟!])([^\s])'), r'$1 $2')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return out;
  }

  /// Removes the last Arabic sentence from the buffer.
  String deleteLastSentence(String buffer) {
    // Split on sentence terminators, keeping non-empty parts.
    final parts = buffer.split(RegExp(r'(?<=[.،؛؟!])\s*'));
    final cleaned = parts.where((p) => p.trim().isNotEmpty).toList();
    if (cleaned.isEmpty) return '';
    cleaned.removeLast();
    return cleaned.join(' ').trim();
  }
}
