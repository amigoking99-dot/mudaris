class AccessibilityNotifier extends ChangeNotifier {
  bool _isVoiceEnabled = false;

  bool get isVoiceEnabled => _isVoiceEnabled;

  void toggleVoice() {
    _isVoiceEnabled = !_isVoiceEnabled;
    notifyListeners();
  }
}