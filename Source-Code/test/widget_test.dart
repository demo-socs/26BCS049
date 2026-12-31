import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/nutrition_metrics.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/models/scan_record.dart';
import 'package:rainwater_calculator/services/analyzer_service.dart';
import 'package:rainwater_calculator/utils/sample_data.dart';

void main() {
  testWidgets('PawScan app shell renders 4-tab navigation', (tester) async {
    await tester.pumpWidget(const PawScanApp());
    expect(find.text('PawScan'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Compare'), findsOneWidget);
    expect(find.text('Pets'), findsOneWidget);
  });

  group('PetProfile', () {
    test('computes life stages for dogs and cats', () {
      final puppy = PetProfile(
        id: '1',
        name: 'Bruno',
        species: Species.dog,
        ageMonths: 6,
        weightKg: 8,
        createdAt: DateTime(2026, 1, 1),
      );
      final seniorDog = puppy.copyWith(ageMonths: 96);
      final seniorCat = puppy.copyWith(species: Species.cat, ageMonths: 132);
      final adultCat = puppy.copyWith(species: Species.cat, ageMonths: 48);

      expect(puppy.lifeStage, LifeStage.puppyKitten);
      expect(seniorDog.lifeStage, LifeStage.senior);
      expect(adultCat.lifeStage, LifeStage.adult);
      expect(seniorCat.lifeStage, LifeStage.senior);
    });

    test('round-trips JSON serialization', () {
      final pet = PetProfile(
        id: 'pet-1',
        name: 'Milo',
        species: Species.cat,
        breed: 'Domestic Shorthair',
        ageMonths: 18,
        weightKg: 4.2,
        allergies: const ['Chicken', 'Dairy'],
        isActive: true,
        createdAt: DateTime(2026, 6, 15),
      );

      final restored = PetProfile.fromJson(pet.toJson());
      expect(restored.id, pet.id);
      expect(restored.name, pet.name);
      expect(restored.species, Species.cat);
      expect(restored.allergies, ['Chicken', 'Dairy']);
      expect(restored.isActive, true);
    });
  });

  group('NutritionMetrics & PriceMetrics', () {
    test('calculates dry-matter protein and price per 100g protein', () {
      const nutrition = NutritionMetrics(
        crudeProteinPct: 27,
        crudeFatPct: 14,
        moisturePct: 10,
      );
      expect(nutrition.dryMatterProteinPct, closeTo(30.0, 0.01));
      expect(nutrition.isMoistureEstimated, false);

      const price = PriceMetrics(price: 1000, weightKg: 2);
      expect(price.pricePerKg, closeTo(500.0, 0.01));
      // 27% protein = 270g/kg; 500 / 270 * 100 = 185.19 per 100g protein
      expect(price.pricePer100gProtein(27), closeTo(185.19, 0.05));
    });
  });

  group('AnalyzerService', () {
    const analyzer = AnalyzerService();

    test('flags toxic ingredients and marks record unsafe', () {
      final dog = PetProfile(
        id: 'd1',
        name: 'Rex',
        species: Species.dog,
        ageMonths: 36,
        weightKg: 20,
        createdAt: DateTime(2026, 1, 1),
      );

      final result = analyzer.analyze(
        id: 'scan-1',
        productName: 'Risky Bites',
        rawLabelText: SampleLabels.dogWarningLabel,
        pet: dog,
      );

      expect(result.suitabilityVerdict, SuitabilityVerdict.unsafe);
      expect(result.flags.any((f) => f.rule.id == 'tox_onion'), true);
      expect(result.flags.any((f) => f.rule.id == 'add_bha'), true);
    });

    test('rates balanced kitten formula suitable for kitten', () {
      final kitten = PetProfile(
        id: 'c1',
        name: 'Luna',
        species: Species.cat,
        ageMonths: 5,
        weightKg: 2.1,
        createdAt: DateTime(2026, 1, 1),
      );

      final result = analyzer.analyze(
        id: 'scan-2',
        productName: 'Salmon Kitten Growth',
        rawLabelText: SampleLabels.catKittenLabel,
        pet: kitten,
      );

      expect(result.suitabilityVerdict, SuitabilityVerdict.suitable);
      expect(result.flags.any((f) => f.rule.id == 'ben_taurine'), true);
    });

    test('detects species mismatch and pet allergy', () {
      final cat = PetProfile(
        id: 'c2',
        name: 'Cleo',
        species: Species.cat,
        ageMonths: 36,
        weightKg: 3.8,
        allergies: const ['Chicken'],
        createdAt: DateTime(2026, 1, 1),
      );

      final result = analyzer.analyze(
        id: 'scan-3',
        productName: 'Adult Dog Chicken',
        rawLabelText: SampleLabels.dogPremiumLabel,
        pet: cat,
      );

      expect(result.flags.any((f) => f.isPetAllergyMatch), true);
      expect(result.notes.any((n) => n.contains('Species mismatch')), true);
    });
  });
}
