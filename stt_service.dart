class STTService {
  final _speech = SpeechToText();
  bool _isInitialized = false;

  Future<bool> init() async {
    try {
      _isInitialized = await _speech.initialize();
      return _isInitialized;
    } catch (e) {
      print("STT Init Error: $e");
      return false;
    }
  }

  Future<void> startListening(Function(String) onResult) async {
    if (!_isInitialized) return;

    try {
      await _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
        },
      );
    } catch (e) {
      print("STT Listen Error: $e");
    }
  }

  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (e) {
      print("STT Stop Error: $e");
    }
  }
}