import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/constants.dart';
import 'package:rainwater_calculator/models/nutrition_metrics.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/models/scan_record.dart';
import 'package:rainwater_calculator/services/analyzer_service.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:rainwater_calculator/utils/sample_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalStorageService', () {
    test('initializes and stores schema version', () async {
      final storage = await LocalStorageService.create();
      expect(storage.schemaVersion, AppConstants.storageSchemaVersion);
    });

    test('persists pet profiles CRUD and preserves active pet on delete',
        () async {
      final storage = await LocalStorageService.create();

      final dog = PetProfile(
        id: 'pet-dog',
        name: 'Bruno',
        species: Species.dog,
        breed: 'Labrador',
        ageMonths: 24,
        weightKg: 28.5,
        allergies: const ['Chicken', 'Soy'],
        healthNotes: 'Sensitive stomach',
        isActive: true,
        createdAt: DateTime(2026, 2, 1),
      );
      final cat = PetProfile(
        id: 'pet-cat',
        name: 'Luna',
        species: Species.cat,
        ageMonths: 8,
        weightKg: 2.8,
        allergies: const ['Dairy'],
        isActive: false,
        createdAt: DateTime(2026, 2, 2),
      );

      await storage.upsertPet(dog);
      await storage.upsertPet(cat);

      final loaded = storage.loadPets();
      expect(loaded.length, 2);
      expect(storage.getPetById('pet-dog')?.breed, 'Labrador');
      expect(storage.getPetById('pet-dog')?.allergies, ['Chicken', 'Soy']);
      expect(storage.getPetById('pet-dog')?.healthNotes, 'Sensitive stomach');
      expect(storage.getPetById('pet-dog')?.isActive, true);
      expect(storage.getPetById('pet-cat')?.lifeStage, LifeStage.puppyKitten);

      // Deleting active pet promotes remaining pet to active
      await storage.deletePet('pet-dog');
      final afterDelete = storage.loadPets();
      expect(afterDelete.length, 1);
      expect(afterDelete.first.id, 'pet-cat');
      expect(afterDelete.first.isActive, true);
    });

    test(
        'persists scanned product, ingredients, protein, moisture, price, warnings, and assessment results',
        () async {
      final storage = await LocalStorageService.create();
      const analyzer = AnalyzerService();

      final dog = PetProfile(
        id: 'pet-1',
        name: 'Rex',
        species: Species.dog,
        ageMonths: 36,
        weightKg: 20,
        allergies: const ['Chicken'],
        createdAt: DateTime(2026, 1, 1),
      );
      await storage.upsertPet(dog);

      final record = analyzer.analyze(
        id: 'scan-101',
        productName: 'Value Adult Dog',
        brand: 'DemoBrand',
        rawLabelText: SampleLabels.dogWarningLabel,
        pet: dog,
        price: const PriceMetrics(price: 1200, weightKg: 3, currency: '₹'),
      );

      await storage.upsertScan(record);

      final restored = storage.getScanById('scan-101');
      expect(restored, isNotNull);
      expect(restored!.productName, 'Value Adult Dog');
      expect(restored.brand, 'DemoBrand');
      expect(restored.targetSpecies, Species.dog);
      expect(restored.targetLifeStage, LifeStage.adult);
      expect(restored.parsedIngredients, contains('onion powder'));
      expect(restored.nutrition.crudeProteinPct, 19);
      expect(restored.nutrition.moisturePct, 10);
      expect(restored.nutrition.dryMatterProteinPct, closeTo(21.1, 0.1));
      expect(restored.price?.price, 1200);
      expect(restored.price?.weightKg, 3);
      expect(restored.price?.pricePerKg, closeTo(400, 0.01));
      expect(restored.flags.any((f) => f.rule.id == 'tox_onion'), true);
      expect(restored.flags.any((f) => f.isPetAllergyMatch), true);
      expect(restored.suitabilityVerdict, SuitabilityVerdict.unsafe);
      expect(restored.evaluatedPetId, 'pet-1');
    });

    test('supports scan history ordering, filtering, favorites, and compare pruning',
        () async {
      final storage = await LocalStorageService.create();
      const analyzer = AnalyzerService();

      final dogScan = analyzer.analyze(
        id: 's1',
        productName: 'Gold Dog Kibble',
        brand: 'AlphaPet',
        rawLabelText: SampleLabels.dogPremiumLabel,
      ).copyWith(scannedAt: DateTime(2026, 5, 1), isFavorite: true);

      final catScan = analyzer.analyze(
        id: 's2',
        productName: 'Ocean Kitten',
        brand: 'MeowCare',
        rawLabelText: SampleLabels.catKittenLabel,
      ).copyWith(scannedAt: DateTime(2026, 5, 10));

      await storage.upsertScan(dogScan);
      await storage.upsertScan(catScan);
      await storage.saveCompareIds(['s1', 's2']);

      // Ordered newest first
      expect(storage.loadScans().map((e) => e.id).toList(), ['s2', 's1']);

      // Filtering
      expect(
        storage.queryScans(favoritesOnly: true).map((e) => e.id).toList(),
        ['s1'],
      );
      expect(
        storage.queryScans(species: Species.cat).map((e) => e.id).toList(),
        ['s2'],
      );
      expect(
        storage.queryScans(query: 'taurine').map((e) => e.id).toList(),
        ['s2'],
      );

      // Deleting scan prunes compare shortlist
      await storage.deleteScan('s1');
      expect(storage.loadScans().map((e) => e.id).toList(), ['s2']);
      expect(storage.loadCompareIds(), ['s2']);
    });

    test('recovers safely from corrupted JSON and exports backup snapshot',
        () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.petsStorageKey: '{not-valid-json',
        AppConstants.scansStorageKey: '[]',
        AppConstants.compareIdsStorageKey: 'bad',
        AppConstants.settingsStorageKey: 'corrupt',
      });

      final storage = await LocalStorageService.create();
      expect(storage.loadPets(), isEmpty);
      expect(storage.loadScans(), isEmpty);
      expect(storage.loadCompareIds(), isEmpty);
      expect(storage.loadSettings().currencySymbol, AppConstants.defaultCurrencySymbol);

      await storage.saveSettings(
        const AppSettings(themeModeName: 'dark', currencySymbol: r'$'),
      );
      final snapshot =
          jsonDecode(storage.exportBackupJson()) as Map<String, dynamic>;
      expect(snapshot['schemaVersion'], AppConstants.storageSchemaVersion);
      expect((snapshot['settings'] as Map<String, dynamic>)['themeModeName'], 'dark');
      expect((snapshot['settings'] as Map<String, dynamic>)['currencySymbol'], r'$');
    });
  });
}
