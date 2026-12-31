import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'ocr_service.dart';

/// On-device offline OCR powered by Google ML Kit Text Recognition (Android/iOS).
class MlKitOcrEngine implements OcrEngine {
  const MlKitOcrEngine();

  @override
  bool get isSupportedOnCurrentPlatform =>
      Platform.isAndroid || Platform.isIOS;

  @override
  Future<OcrResult> recognizeText(String imagePath) async {
    if (!isSupportedOnCurrentPlatform) {
      return OcrResult.failure(
        'On-device ML Kit OCR is available on Android and iOS builds. '
        'Paste or edit the label text manually on this platform.',
      );
    }

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      final text = recognized.text.trim();
      if (text.isEmpty) {
        return OcrResult.failure(
          'No readable text detected in the image. Retake in brighter lighting or edit manually.',
        );
      }
      return OcrResult.success(text);
    } catch (e) {
      return OcrResult.failure('ML Kit OCR failed: $e');
    } finally {
      await recognizer.close();
    }
  }
}

OcrEngine createPlatformOcrEngine() => const MlKitOcrEngine();
