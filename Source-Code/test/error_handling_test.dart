import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/scan_screen.dart';
import 'package:rainwater_calculator/services/ocr_service.dart';

class _FailingOcrEngine implements OcrEngine {
  const _FailingOcrEngine();

  @override
  bool get isSupportedOnCurrentPlatform => true;

  @override
  Future<OcrResult> recognizeText(String imagePath) async {
    return OcrResult.failure(
      'OCR failed: image appears blurry or unreadable.',
    );
  }
}

void main() {
  testWidgets('handles camera permission denial with retry and manual entry options',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(
      MaterialApp(
        home: ScanScreen(
          appState: state,
          imagePickerOverride: (_) async {
            throw Exception('camera_access_denied: Permission denied');
          },
        ),
      ),
    );

    await tester.tap(find.text('Capture photo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Camera permission denied'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Enter manually'), findsOneWidget);
  });

  testWidgets('handles blurry/unreadable OCR failure without crashing',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(ocrService: OcrService(engine: const _FailingOcrEngine()));
    await tester.pumpWidget(
      MaterialApp(
        home: ScanScreen(
          appState: state,
          imagePickerOverride: (_) async => PickedLabelImage(
            bytes: Uint8List.fromList([
              0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
              0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
              0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
              0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
              0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, //
              0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
              0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, //
              0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
              0x42, 0x60, 0x82,
            ]),
            name: 'blurry.png',
            path: '/tmp/blurry.png',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Upload from gallery'));
    await tester.pumpAndSettle();

    expect(find.textContaining('blurry or unreadable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Enter manually'), findsOneWidget);
  });

  testWidgets('rejects invalid numeric nutrition input cleanly without crashing',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(MaterialApp(home: ScanScreen(appState: state)));

    await tester.enterText(
      find.widgetWithText(TextField, 'Ingredient & guaranteed analysis text *'),
      'Ingredients: chicken, rice.',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Protein % (override)'),
      '70',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Moisture % (override)'),
      '50',
    );

    await tester.ensureVisible(find.text('Analyze & save offline'));
    await tester.tap(find.text('Analyze & save offline'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('cannot exceed 100%'),
      findsOneWidget,
    );
    expect(state.scans, isEmpty);
  });
}
