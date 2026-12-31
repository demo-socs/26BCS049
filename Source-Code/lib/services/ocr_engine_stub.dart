import 'ocr_service.dart';

OcrEngine createPlatformOcrEngine() => const ManualFallbackOcrEngine();
