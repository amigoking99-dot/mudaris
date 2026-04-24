class OCRService {
  Future<String> extractText(String path) async {
    try {
      final inputImage = InputImage.fromFilePath(path);
      final textRecognizer = TextRecognizer();

      final recognizedText = await textRecognizer.processImage(inputImage);

      if (recognizedText.text.isEmpty) {
        throw Exception("No text found");
      }

      return recognizedText.text;
    } catch (e) {
      print("OCR Error: $e");
      return "";
    }
  }
}