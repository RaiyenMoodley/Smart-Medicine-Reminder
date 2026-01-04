import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer();
  
  Future<String> extractTextFromImage(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);
      
      return recognizedText.text;
    } catch (e) {
      throw Exception('OCR extraction failed: $e');
    } finally {
      await _textRecognizer.close();
    }
  }
  
  Future<String> extractTextFromFile(File imageFile) async {
    return await extractTextFromImage(imageFile.path);
  }
  
  void dispose() {
    _textRecognizer.close();
  }
}

