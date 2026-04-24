// test/voice_command_dispatcher_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mudaris_accessible/services/stt/voice_command_dispatcher.dart';

void main() {
  final d = VoiceCommandDispatcher();

  group('classify', () {
    test('start-answer synonyms', () {
      expect(d.classify('ابدأ الإجابة'), VoiceIntent.startAnswer);
      expect(d.classify('ابدا الاجابة'), VoiceIntent.startAnswer);
      expect(d.classify('سجل الإجابة'), VoiceIntent.startAnswer);
    });

    test('save-answer synonyms', () {
      expect(d.classify('احفظ الإجابة'), VoiceIntent.saveAnswer);
      expect(d.classify('حفظ'), VoiceIntent.saveAnswer);
    });

    test('navigation commands', () {
      expect(d.classify('السؤال التالي'), VoiceIntent.next);
      expect(d.classify('السؤال السابق'), VoiceIntent.previous);
      expect(d.classify('أعد'), VoiceIntent.repeat);
      expect(d.classify('كرر'), VoiceIntent.repeat);
    });

    test('stop + delete-last', () {
      expect(d.classify('توقف'), VoiceIntent.stop);
      expect(d.classify('قف'), VoiceIntent.stop);
      expect(d.classify('امسح آخر جملة'), VoiceIntent.deleteLast);
    });

    test('long transcripts are treated as content, not commands', () {
      const long =
          'الإجابة الأولى هي أن الخلية النباتية تمتلك جداراً خلوياً بينما الحيوانية لا تمتلكه';
      expect(d.classify(long), VoiceIntent.none);
    });

    test('empty transcript returns none', () {
      expect(d.classify(''), VoiceIntent.none);
      expect(d.classify('   '), VoiceIntent.none);
    });
  });

  group('applyPunctuation', () {
    test('replaces spoken punctuation tokens', () {
      expect(
        d.applyPunctuation('الخلية تحتوي على نواة فاصلة وسيتوبلازم نقطة'),
        'الخلية تحتوي على نواة، وسيتوبلازم.',
      );
    });

    test('replaces "سطر جديد" with newline', () {
      expect(
        d.applyPunctuation('الفقرة الأولى سطر جديد الفقرة الثانية'),
        'الفقرة الأولى\nالفقرة الثانية',
      );
    });
  });

  group('deleteLastSentence', () {
    test('removes content after last terminator', () {
      const input = 'الجملة الأولى. الجملة الثانية.';
      final out = d.deleteLastSentence(input);
      expect(out.trim(), 'الجملة الأولى.');
    });

    test('on empty buffer returns empty', () {
      expect(d.deleteLastSentence(''), '');
    });
  });
}
