import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/models/scan_record.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/history_screen.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Persistent history & auto-recalculation', () {
    test('recalculates linked scan automatically when pet sensitivities change',
        () async {
      final storage = await LocalStorageService.create();
      final state = AppState(storage: storage);

      final dog = PetProfile(
        id: 'pet-1',
        name: 'Max',
        species: Species.dog,
        ageMonths: 24,
        weightKg: 18,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      );
      await state.upsertPet(dog);

      final scan = state.analyzer.analyze(
        id: 'scan-1',
        productName: 'Chicken Adult Dog',
        rawLabelText:
            'Complete and balanced Adult Dog Food. '
            'Ingredients: chicken, brown rice, salmon oil. '
            'Guaranteed Analysis: Crude Protein 26%, Crude Fat 14%, Moisture 10%.',
        pet: dog,
      );
      await state.addScan(scan);
      expect(scan.suitabilityVerdict, SuitabilityVerdict.suitable);

      // Update pet profile to add Chicken sensitivity
      await state.upsertPet(dog.copyWith(allergies: const ['Chicken']));

      final recalculated = storage.getScanById('scan-1');
      expect(recalculated, isNotNull);
      expect(recalculated!.flags.any((f) => f.isPetAllergyMatch), true);
      expect(
        recalculated.suitabilityVerdict,
        isNot(SuitabilityVerdict.suitable),
      );
    });

    test('rescanRecord and deletePet recalculate and persist updated records',
        () async {
      final storage = await LocalStorageService.create();
      final state = AppState(storage: storage);

      final cat = PetProfile(
        id: 'cat-1',
        name: 'Cleo',
        species: Species.cat,
        ageMonths: 36,
        weightKg: 4,
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      );
      await state.upsertPet(cat);

      final scan = state.analyzer.analyze(
        id: 'scan-2',
        productName: 'Adult Cat Food',
        rawLabelText:
            'Complete and balanced Adult Cat Food. '
            'Ingredients: salmon, taurine, fish oil. '
            'Guaranteed Analysis: Crude Protein 34%, Crude Fat 15%, Moisture 10%.',
        pet: cat,
      );
      await state.addScan(scan);
      expect(scan.evaluatedPetId, 'cat-1');

      final rescanned = await state.rescanRecord('scan-2');
      expect(rescanned, isNotNull);
      expect(rescanned!.suitabilityVerdict, SuitabilityVerdict.suitable);

      await state.deletePet('cat-1');
      expect(storage.getScanById('scan-2')?.evaluatedPetId, isNull);
    });

    testWidgets('HistoryScreen renders search, saved filter, and product actions',
        (tester) async {
      final storage = await LocalStorageService.create();
      final state = AppState(storage: storage);

      final saved = state.analyzer
          .analyze(
            id: 'h1',
            productName: 'Saved Salmon Kibble',
            rawLabelText:
                'Complete Adult Cat Food. Ingredients: salmon, taurine.',
          )
          .copyWith(isFavorite: true);
      await state.addScan(saved);

      await tester.pumpWidget(
        MaterialApp(home: HistoryScreen(appState: state)),
      );

      expect(find.text('Saved Salmon Kibble'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.byTooltip('Recalculate all with latest rules & pets'), findsOneWidget);
      expect(find.byTooltip('Product actions'), findsOneWidget);
    });
  });
}
