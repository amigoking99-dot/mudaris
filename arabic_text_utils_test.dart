// test/arabic_text_utils_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mudaris_accessible/core/utils/arabic_text_utils.dart';

void main() {
  group('normalizeForMatching', () {
    test('strips tashkeel (diacritics)', () {
      final out = ArabicTextUtils.normalizeForMatching('عَرِّفْ الْخَلِيَّةَ');
      expect(out.contains('\u064E'), isFalse); // fatha
      expect(out.contains('\u0650'), isFalse); // kasra
      expect(out.contains('\u064F'), isFalse); // damma
      expect(out.contains('\u0651'), isFalse); // shadda
    });

    test('unifies hamza variants to bare alef', () {
      expect(
        ArabicTextUtils.normalizeForMatching('أبدأ'),
        ArabicTextUtils.normalizeForMatching('ابدا'),
      );
      expect(
        ArabicTextUtils.normalizeForMatching('إجابة'),
        ArabicTextUtils.normalizeForMatching('اجابة'),
      );
    });

    test('unifies ya / alef maqsura', () {
      expect(
        ArabicTextUtils.normalizeForMatching('على'),
        ArabicTextUtils.normalizeForMatching('علي'),
      );
    });

    test('unifies ta-marbuta to ha', () {
      expect(
        ArabicTextUtils.normalizeForMatching('خلية'),
        ArabicTextUtils.normalizeForMatching('خليه'),
      );
    });

    test('strips tatweel', () {
      expect(
        ArabicTextUtils.normalizeForMatching('كــتــاب'),
        ArabicTextUtils.normalizeForMatching('كتاب'),
      );
    });
  });

  group('digit conversion', () {
    test('Arabic-Indic → Western', () {
      expect(ArabicTextUtils.convertDigitsToWestern('السؤال ٣'), 'السؤال 3');
      expect(ArabicTextUtils.convertDigitsToWestern('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    });

    test('Western → Arabic-Indic', () {
      expect(ArabicTextUtils.convertDigitsToArabic('page 12'), 'page ١٢');
    });
  });

  group('cleanForTts', () {
    test('removes extra whitespace', () {
      expect(ArabicTextUtils.cleanForTts('  عرّف    الخلية  '), 'عرّف الخلية');
    });
  });
}
