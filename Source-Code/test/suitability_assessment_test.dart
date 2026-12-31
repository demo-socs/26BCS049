import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/models/scan_record.dart';
import 'package:rainwater_calculator/services/analyzer_service.dart';

void main() {
  const analyzer = AnalyzerService();

  group('Suitability assessment with product type & adequacy', () {
    test('detects complete & balanced dog food', () {
      final dog = PetProfile(
        id: 'd1',
        name: 'Rocky',
        species: Species.dog,
        ageMonths: 36,
        weightKg: 20,
        createdAt: DateTime(2026, 1, 1),
      );

      final result = analyzer.analyze(
        id: 's1',
        productName: 'Complete Adult Dog',
        rawLabelText:
            'Adult Dog Food. Formulated to meet AAFCO dog food nutrient profiles for maintenance. '
            'Ingredients: chicken, brown rice, salmon oil, mixed tocopherols. '
            'Guaranteed Analysis: Crude Protein 26%, Crude Fat 14%, Moisture 10%.',
        pet: dog,
      );

      expect(result.productType, ProductType.completeFood);
      expect(result.adequacy, NutritionalAdequacy.completeAndBalanced);
      expect(result.adequacyStatement, isNotNull);
      expect(result.suitabilityVerdict, SuitabilityVerdict.suitable);
    });

    test('distinguishes treats and flags intermittent feeding statements', () {
      final result = analyzer.analyze(
        id: 's2',
        productName: 'Crunchy Training Bites',
        rawLabelText:
            'Dog Treats. For intermittent or supplemental feeding only. '
            'Ingredients: chicken, oat flour, glycerin.',
      );

      expect(result.productType, ProductType.treat);
      expect(result.adequacy, NutritionalAdequacy.intermittentOnly);
      expect(result.notes.any((n) => n.contains('Treat / Snack')), true);
      expect(
        result.notes.any((n) => n.contains('intermittent or supplemental')),
        true,
      );
    });

    test('distinguishes supplements', () {
      final result = analyzer.analyze(
        id: 's3',
        productName: 'Omega Joint Chew',
        rawLabelText:
            'Daily Joint Supplement for dogs. Ingredients: salmon oil, glucosamine.',
      );

      expect(result.productType, ProductType.supplement);
      expect(result.notes.any((n) => n.contains('Supplement')), true);
    });

    test('returns Unknown verdict when critical label data is missing', () {
      final result = analyzer.analyze(
        id: 's4',
        productName: 'Mystery Bag',
        rawLabelText: 'Ingredients: peas, carrots, sweet potato.',
      );

      expect(result.productType, ProductType.unknown);
      expect(result.adequacy, NutritionalAdequacy.unknown);
      expect(result.targetSpecies, isNull);
      expect(result.targetLifeStage, LifeStage.unknown);
      expect(result.suitabilityVerdict, SuitabilityVerdict.unknown);
    });
  });
}
