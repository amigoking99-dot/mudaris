class TTSService {
  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String text) async {
    if (text.isEmpty) return;

    try {
      await _tts.setLanguage("en-US");
      await _tts.setSpeechRate(0.5);
      await _tts.speak(text);
    } catch (e) {
      print("TTS Error: $e");
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      print("TTS Stop Error: $e");
    }
  }
}