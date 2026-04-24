class SessionNotifier extends ChangeNotifier {
  List<String> _answers = [];

  List<String> get answers => _answers;

  void addAnswer(String answer) {
    if (answer.isEmpty) return;

    _answers.add(answer);
    notifyListeners();
  }

  void resetSession() {
    _answers.clear();
    notifyListeners();
  }
}