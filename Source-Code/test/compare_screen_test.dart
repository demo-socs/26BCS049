import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/nutrition_metrics.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/compare_screen.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'compares saved foods side by side and explains differences without declaring a universal best',
      (tester) async {
    tester.view.physicalSize = const Size(1100, 1400);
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
      weightKg: 8,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    );
    await state.upsertPet(puppy);

    final scanA = state.analyzer.analyze(
      id: 'a1',
      productName: 'Alpha Puppy',
      rawLabelText:
          'Puppy Dog Food. Ingredients: chicken, brown rice, salmon oil. '
          'Guaranteed Analysis: Crude Protein 30%, Moisture 10%.',
      pet: puppy,
      price: const PriceMetrics(price: 1500, weightKg: 3, currency: '₹'),
    );
    final scanB = state.analyzer.analyze(
      id: 'b1',
      productName: 'Budget Adult',
      rawLabelText:
          'Adult Dog Food. Ingredients: corn, meat by-products, BHA. '
          'Guaranteed Analysis: Crude Protein 20%, Moisture 10%.',
      pet: puppy,
      price: const PriceMetrics(price: 900, weightKg: 3, currency: '₹'),
    );

    await state.addScan(scanA);
    await state.addScan(scanB);
    await state.toggleCompare('a1');
    await state.toggleCompare('b1');

    await tester.pumpWidget(
      MaterialApp(home: CompareScreen(appState: state)),
    );

    expect(find.text('Pet age suitability'), findsOneWidget);
    expect(find.text('Key differences & trade-offs'), findsOneWidget);
    expect(
      find.textContaining('no universal best food'),
      findsOneWidget,
    );
    expect(find.textContaining('Protein: Alpha Puppy has'), findsOneWidget);
    expect(
      find.textContaining('Ingredient warnings: Alpha Puppy has fewer flagged items'),
      findsOneWidget,
    );
    expect(find.textContaining('Budget Adult costs'), findsOneWidget);
    expect(find.textContaining('Matches Alpha Puppy'), findsOneWidget);
    expect(find.textContaining('Mismatches Budget Adult'), findsOneWidget);
    expect(find.textContaining('★'), findsNothing);
  });
}
