// test/question_parser_test.dart
//
// Coverage:
//   - Each starter pattern detects a new question boundary
//   - Continuation lines are appended to the preceding question
//   - MCQ classification picks up أ) ب) ج) د) option lines
//   - The paragraph-split fallback kicks in when no numbering present

import 'package:flutter_test/flutter_test.dart';
import 'package:mudaris_accessible/data/models/models.dart';
import 'package:mudaris_accessible/services/ocr/question_parser.dart';

void main() {
  final parser = QuestionParser();

  group('starter patterns', () {
    test('detects "السؤال الأول/الثاني" form', () {
      const input = '''
السؤال الأول: عرّف الخلية الحية.
السؤال الثاني: قارن بين النبات والحيوان.
''';
      final result = parser.parseFromText(input);
      expect(result.length, 2);
      expect(result[0].displayText, contains('عرّف الخلية'));
      expect(result[1].displayText, contains('قارن'));
    });

    test('detects "س١" and "س 2" forms', () {
      const input = '''
س١ / ما هي وظيفة الميتوكوندريا؟
س 2 - اذكر مكونات الدم.
''';
      final result = parser.parseFromText(input);
      expect(result.length, 2);
    });

    test('detects numeric "1-" and "٢)" forms', () {
      const input = '''
1- ما عدد الكروموسومات في الخلية الجسمية؟
٢) علّل: لون أوراق النبات أخضر.
''';
      final result = parser.parseFromText(input);
      expect(result.length, 2);
    });

    test('detects ordinal openers (أولاً، ثانياً)', () {
      const input = '''
أولاً: اذكر مراحل الانقسام الخيطي.
ثانياً: قارن بين DNA و RNA.
''';
      final result = parser.parseFromText(input);
      expect(result.length, 2);
    });

    test('detects imperative openers (أجب، اختر، علّل، اذكر)', () {
      const input = '''
أجب عن ثلاثة من الأسئلة التالية.
اختر الإجابة الصحيحة لكل فقرة.
علّل: ارتفاع درجة حرارة الجسم عند العدوى.
اذكر ثلاثة أمثلة على الكائنات وحيدة الخلية.
''';
      final result = parser.parseFromText(input);
      expect(result.length, greaterThanOrEqualTo(3));
    });
  });

  group('continuation handling', () {
    test('non-matching lines append to previous question', () {
      const input = '''
السؤال الأول: قارن بين:
الخلية النباتية والخلية الحيوانية
من حيث التركيب.
''';
      final result = parser.parseFromText(input);
      expect(result.length, 1);
      expect(result.first.displayText, contains('النباتية'));
      expect(result.first.displayText, contains('التركيب'));
    });
  });

  group('MCQ classification', () {
    test('detects options starting with أ) ب) ج) د)', () {
      const input = '''
س١: الميتوكوندريا مسؤولة عن:
أ) تركيب البروتين
ب) إنتاج الطاقة
ج) الهضم
د) تخزين الماء
''';
      final result = parser.parseFromText(input);
      expect(result.length, 1);
      expect(result.first.type, QuestionType.mcq);
    });
  });

  group('fallback behavior', () {
    test('blank-line paragraphs become questions when no numbering', () {
      const input = '''
اكتب عن أهمية التنوع الحيوي في البيئة.

ناقش تأثير التلوث على الكائنات المائية.
''';
      final result = parser.parseFromText(input);
      expect(result.length, 2);
      expect(result.every((q) => q.needsReview), isTrue,
          reason: 'fallback questions should be marked for review');
    });

    test('empty input returns empty list', () {
      expect(parser.parseFromText('').isEmpty, isTrue);
      expect(parser.parseFromText('   \n  \n').isEmpty, isTrue);
    });
  });
}
