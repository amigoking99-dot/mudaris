// lib/services/ocr/question_parser.dart
//
// Arabic question segmenter.
//
// Input:  raw OCR lines (possibly merged blocks).
// Output: a list of Question candidates with detected start boundaries.
//
// Strategy (deterministic, auditable — no ML dependency for the MVP):
//   1) Split input into logical lines.
//   2) For each line, test an ORDERED list of regex patterns. First match wins.
//      These patterns encode typical Arabic exam question openers:
//        - السؤال الأول/الثاني/...
//        - س١ ، س1 ، س ٢
//        - ١-  ،  1-  ، 2)  ، ٣.
//        - أولاً، ثانياً، ...
//        - أجب / اختر / ضع / اكتب / عرّف / اذكر / قارن / علل  (imperative openers)
//   3) Each matched line starts a new Question; subsequent non-match lines
//      are appended as continuation until the next match.
//   4) If no match is ever found, fall back to blank-line separation
//      (each paragraph becomes a "question" — clearly imperfect, but better
//      than silently dropping content).
//   5) We also classify each question (MCQ vs essay vs short) by looking at
//      trailing lines (presence of أ) ب) ج) د)  → MCQ).

import '../../core/utils/arabic_text_utils.dart';
import '../../core/utils/logger.dart';
import '../../data/models/models.dart';

class ParsedQuestion {
  final String rawText;
  final String displayText;
  final double confidence;
  final QuestionType type;
  final bool needsReview;

  const ParsedQuestion({
    required this.rawText,
    required this.displayText,
    required this.confidence,
    required this.type,
    required this.needsReview,
  });
}

class QuestionParser {
  // Ordered — first match wins.
  static final List<RegExp> _startPatterns = [
    // السؤال الأول/الثاني/...
    RegExp(
      r'^\s*السؤال\s+(الأول|الأولى|الثاني|الثالث|الرابع|الخامس|السادس|السابع|الثامن|التاسع|العاشر|الحادي\s+عشر|الثاني\s+عشر)\b',
    ),
    // س1  س ١  س-1  س:1
    RegExp(r'^\s*س\s*[:\-.)]?\s*[\d٠-٩]+\s*[:\-.)]?'),
    // 1-  ١-  1)  ١)  1.  ١.
    RegExp(r'^\s*[\d٠-٩]+\s*[-.)]\s+'),
    // أولاً، ثانياً، ...
    RegExp(r'^\s*(أولا|أولاً|ثانيا|ثانياً|ثالثا|ثالثاً|رابعا|رابعاً|خامسا|خامساً|سادسا|سادساً|سابعا|سابعاً|ثامنا|ثامناً|تاسعا|تاسعاً|عاشرا|عاشراً)\b[:\s]'),
    // Imperative openers (أجب / اختر / ضع / اكتب / عرّف / اذكر / قارن / علل / صف / ناقش / وضّح)
    RegExp(r'^\s*(أجب|اختر|ضع|اكتب|عرف|عرّف|اذكر|قارن|علل|صف|ناقش|وضح|وضّح|ارسم|احسب|استنتج|ميز|ميّز)\b'),
  ];

  // MCQ option marker, e.g., "أ)" "ب-" "ج." and Latin "A) B)"
  static final RegExp _mcqOption = RegExp(
    r'^\s*(?:[أابجدهو]|[ABCDE])\s*[-.)]\s+',
  );

  /// Main entry point — parses a list of OCR lines into questions.
  List<ParsedQuestion> parseFromLines(List<String> lines) {
    final cleaned = lines
        .map((l) => l.trimRight())
        .where((l) => l.trim().isNotEmpty)
        .toList();

    if (cleaned.isEmpty) return const [];

    // Pass 1: identify start indices.
    final starts = <int>[];
    for (var i = 0; i < cleaned.length; i++) {
      if (_matchesStart(cleaned[i])) starts.add(i);
    }

    // Fallback: blank-line paragraphs if nothing matched.
    if (starts.isEmpty) {
      appLogger.w('No question markers found — falling back to paragraph split');
      return _paragraphFallback(cleaned);
    }

    // Pass 2: build question chunks.
    starts.add(cleaned.length); // sentinel
    final questions = <ParsedQuestion>[];
    for (var i = 0; i < starts.length - 1; i++) {
      final chunk = cleaned.sublist(starts[i], starts[i + 1]);
      final raw = chunk.join('\n');
      final display = _prepareDisplay(raw);
      final type = _classify(chunk);
      final needsReview = raw.length < 8 || _looksLikeNoise(raw);
      questions.add(ParsedQuestion(
        rawText: raw,
        displayText: display,
        confidence: needsReview ? 0.6 : 0.88,
        type: type,
        needsReview: needsReview,
      ));
    }

    return questions;
  }

  /// Convenience: accepts the full OCR dump (any line separator).
  List<ParsedQuestion> parseFromText(String text) {
    return parseFromLines(text.split(RegExp(r'[\r\n]+')));
  }

  bool _matchesStart(String line) {
    final normalized = ArabicTextUtils.normalizeForMatching(line);
    for (final re in _startPatterns) {
      if (re.hasMatch(normalized) || re.hasMatch(line)) return true;
    }
    return false;
  }

  QuestionType _classify(List<String> chunk) {
    final hasOptions = chunk.skip(1).any((l) => _mcqOption.hasMatch(l));
    if (hasOptions) return QuestionType.mcq;

    final text = chunk.join(' ');
    if (RegExp(r'اشرح|ناقش|وضح|قارن|حلل|علل').hasMatch(text)) {
      return QuestionType.essay;
    }
    if (text.length < 120) return QuestionType.shortAnswer;
    return QuestionType.essay;
  }

  String _prepareDisplay(String raw) {
    // Keep text as-is for sighted users; cleaning is done just before TTS.
    return raw.trim();
  }

  bool _looksLikeNoise(String s) {
    final arabicChars = RegExp(r'[\u0600-\u06FF]').allMatches(s).length;
    return arabicChars < s.length * 0.3;
  }

  List<ParsedQuestion> _paragraphFallback(List<String> lines) {
    final joined = lines.join('\n');
    final paragraphs = joined
        .split(RegExp(r'\n{2,}'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    return paragraphs
        .map((p) => ParsedQuestion(
              rawText: p,
              displayText: p,
              confidence: 0.45, // low — user should review
              type: QuestionType.unknown,
              needsReview: true,
            ))
        .toList();
  }
}
