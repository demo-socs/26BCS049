import 'ocr_engine_stub.dart'
    if (dart.library.io) 'ocr_engine_io.dart';

/// Result returned by an OCR extraction attempt.
class OcrResult {
  const OcrResult({
    required this.text,
    required this.isSuccess,
    this.errorMessage,
  });

  final String text;
  final bool isSuccess;
  final String? errorMessage;

  factory OcrResult.success(String text) =>
      OcrResult(text: text, isSuccess: true);

  factory OcrResult.failure(String message) =>
      OcrResult(text: '', isSuccess: false, errorMessage: message);
}

/// Abstract OCR engine interface so on-device ML Kit runs on Android/iOS
/// while web/tests remain 100% decoupled and offline.
abstract class OcrEngine {
  bool get isSupportedOnCurrentPlatform;
  Future<OcrResult> recognizeText(String imagePath);
}

/// Default fallback engine used on web or unsupported platforms.
class ManualFallbackOcrEngine implements OcrEngine {
  const ManualFallbackOcrEngine();

  @override
  bool get isSupportedOnCurrentPlatform => false;

  @override
  Future<OcrResult> recognizeText(String imagePath) async {
    return OcrResult.failure(
      'Camera OCR is not available on this platform yet. Paste or edit the label text manually.',
    );
  }
}

/// Modular service for extracting pet food label text without paid APIs.
class OcrService {
  OcrService({OcrEngine? engine})
      : _engine = engine ?? createPlatformOcrEngine();

  final OcrEngine _engine;

  bool get isCameraOcrAvailable => _engine.isSupportedOnCurrentPlatform;

  Future<OcrResult> extractTextFromImage(String imagePath) async {
    if (imagePath.trim().isEmpty) {
      return OcrResult.failure('No image selected.');
    }
    try {
      return await _engine.recognizeText(imagePath);
    } catch (e) {
      return OcrResult.failure('Unable to read label image: $e');
    }
  }
}
