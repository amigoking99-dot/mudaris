class InputValidator {
  static bool isValidText(String? text) {
    return text != null && text.trim().isNotEmpty;
  }
}