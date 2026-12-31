import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/nutrition_metrics.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/models/scan_record.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/scan_result_screen.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'displays product details, age suitability, transparent reasons, and allows editing OCR text',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = await LocalStorageService.create();
    final state = AppState(storage: storage);
    final puppy = PetProfile(
      id: 'p1',
      name: 'Bruno',
      species: Species.dog,
      ageMonths: 6,
      weightKg: 7.5,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    );
    await state.upsertPet(puppy);

    final initial = state.analyzer.analyze(
      id: 'scan-ocr-1',
      productName: 'Daily Dog Kibble',
      brand: 'VetChoice',
      rawLabelText:
          'Adult Dog Food. Ingredients: chicken, rice, onion powder. '
          'Guaranteed Analysis: Crude Protein 24%, Moisture 10%.',
      pet: puppy,
      price: const PriceMetrics(price: 1200, weightKg: 3, currency: '₹'),
    );
    await state.addScan(initial);

    await tester.pumpWidget(
      MaterialApp(
        home: ScanResultScreen(appState: state, record: initial),
      ),
    );

    // Core details
    expect(find.text('Daily Dog Kibble'), findsOneWidget);
    expect(find.text('Moisture'), findsOneWidget);
    expect(find.text('10.0%'), findsOneWidget);
    expect(find.text('₹1200'), findsOneWidget);
    expect(find.text('Life-stage mismatch for Bruno'), findsOneWidget);
    expect(find.textContaining('Base score starts at 100'), findsOneWidget);
    expect(find.text('Unsafe'), findsOneWidget);

    // Verify extracted ingredients in the record & UI
    final extractedHeader = find.textContaining('Extracted ingredients');
    expect(extractedHeader, findsOneWidget);
    expect(initial.parsedIngredients, contains('chicken'));
    expect(initial.parsedIngredients, contains('onion powder'));

    // Edit OCR text to fix typo / remove onion and set puppy formula
    final editBtn = find.text('Edit text');
    await tester.ensureVisible(editBtn);
    await tester.pumpAndSettle();
    await tester.tap(editBtn);
    await tester.pumpAndSettle();

    final dialogField = find.widgetWithText(TextField, 'Raw extracted text');
    await tester.enterText(
      dialogField,
      'Puppy Dog Food. Ingredients: chicken, brown rice, salmon oil, mixed tocopherols. '
      'Guaranteed Analysis: Crude Protein 28%, Crude Fat 16%, Moisture 10%.',
    );
    await tester.tap(find.text('Re-analyze'));
    await tester.pumpAndSettle();

    // Verify re-analyzed state persisted and UI updated
    expect(
      storage.getScanById('scan-ocr-1')?.suitabilityVerdict,
      SuitabilityVerdict.suitable,
    );
    await tester.ensureVisible(find.text('Daily Dog Kibble'));
    await tester.pumpAndSettle();
    expect(find.text('Suitable'), findsOneWidget);
    expect(find.text('Age match for Bruno'), findsOneWidget);
  });
}
