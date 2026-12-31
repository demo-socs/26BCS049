import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/scan_screen.dart';
import 'package:rainwater_calculator/widgets/label_image_preview.dart';

// Valid 1x1 transparent PNG
final Uint8List _kSamplePng = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, //
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, //
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, //
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, //
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, //
  0x42, 0x60, 0x82,
]);

void main() {
  testWidgets('uploads label image, confirms success, toggles crop, and removes',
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
          imagePickerOverride: (_) async => PickedLabelImage(
            bytes: _kSamplePng,
            name: 'dog_label.png',
          ),
        ),
      ),
    );

    expect(find.text('Capture photo'), findsOneWidget);
    expect(find.text('Upload from gallery'), findsOneWidget);

    await tester.tap(find.text('Upload from gallery'));
    await tester.pumpAndSettle();

    expect(find.byType(LabelImagePreview), findsOneWidget);
    expect(find.textContaining('Uploaded successfully'), findsOneWidget);
    expect(find.textContaining('dog_label.png'), findsOneWidget);

    // Toggle crop controls
    final cropButton = find.text('Crop');
    await tester.ensureVisible(cropButton);
    await tester.pumpAndSettle();
    await tester.tap(cropButton);
    await tester.pumpAndSettle();
    expect(find.text('Apply crop'), findsOneWidget);
    expect(find.byType(RangeSlider), findsNWidgets(2));

    final applyButton = find.text('Apply crop');
    await tester.ensureVisible(applyButton);
    await tester.pumpAndSettle();
    await tester.tap(applyButton);
    await tester.pumpAndSettle();
    expect(find.text('Apply crop'), findsNothing);

    // Remove image restores capture/upload card
    final removeButton = find.text('Remove');
    await tester.ensureVisible(removeButton);
    await tester.pumpAndSettle();
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    expect(find.text('Capture photo'), findsOneWidget);
  });
}
