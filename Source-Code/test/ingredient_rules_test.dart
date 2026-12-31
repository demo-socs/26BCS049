import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/core/ingredient_rules.dart';
import 'package:rainwater_calculator/models/ingredient_flag.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/services/analyzer_service.dart';

void main() {
  const analyzer = AnalyzerService();

  group('Verified dog & cat ingredient rules', () {
    test('every rule includes a non-empty explanation and reference source', () {
      for (final rule in kIngredientRules) {
        expect(rule.summary.trim(), isNotEmpty, reason: rule.id);
        expect(rule.recommendation.trim(), isNotEmpty, reason: rule.id);
        expect(rule.source.trim(), isNotEmpty, reason: rule.id);
      }
    });

    test('applies dog-specific hazards only to dogs', () {
      final dog = PetProfile(
        id: 'd1',
        name: 'Buddy',
        species: Species.dog,
        ageMonths: 24,
        weightKg: 14,
        createdAt: DateTime(2026, 1, 1),
      );
      final cat = dog.copyWith(id: 'c1', name: 'Whiskers', species: Species.cat);

      const label = 'Ingredients: chicken, xylitol, grapes, macadamia nut.';
      final dogResult = analyzer.analyze(
        id: 's-dog',
        productName: 'Test Dog',
        rawLabelText: label,
        pet: dog,
      );
      final catResult = analyzer.analyze(
        id: 's-cat',
        productName: 'Test Cat',
        rawLabelText: label,
        pet: cat,
      );

      expect(dogResult.flags.any((f) => f.rule.id == 'tox_xylitol'), true);
      expect(dogResult.flags.any((f) => f.rule.id == 'tox_grapes'), true);
      expect(dogResult.flags.any((f) => f.rule.id == 'tox_macadamia'), true);

      expect(catResult.flags.any((f) => f.rule.id == 'tox_xylitol'), false);
      expect(catResult.flags.any((f) => f.rule.id == 'tox_grapes'), false);
      expect(catResult.flags.any((f) => f.rule.id == 'tox_macadamia'), false);
    });

    test('applies cat-specific hazards only to cats', () {
      final cat = PetProfile(
        id: 'c1',
        name: 'Luna',
        species: Species.cat,
        ageMonths: 36,
        weightKg: 4,
        createdAt: DateTime(2026, 1, 1),
      );
      final dog = cat.copyWith(id: 'd1', name: 'Rex', species: Species.dog);

      const label = 'Ingredients: fish, propylene glycol, tea tree oil.';
      final catResult = analyzer.analyze(
        id: 's-cat-2',
        productName: 'Test Cat 2',
        rawLabelText: label,
        pet: cat,
      );
      final dogResult = analyzer.analyze(
        id: 's-dog-2',
        productName: 'Test Dog 2',
        rawLabelText: label,
        pet: dog,
      );

      expect(
        catResult.flags.any((f) => f.rule.id == 'tox_propylene_glycol'),
        true,
      );
      expect(
        catResult.flags.any((f) => f.rule.id == 'tox_cat_essential_oils'),
        true,
      );
      expect(
        dogResult.flags.any((f) => f.rule.id == 'tox_propylene_glycol'),
        false,
      );
    });

    test('separates hazards, owner sensitivities, and uncertain ingredients', () {
      final dog = PetProfile(
        id: 'd2',
        name: 'Max',
        species: Species.dog,
        ageMonths: 30,
        weightKg: 18,
        allergies: const ['Chicken'],
        createdAt: DateTime(2026, 1, 1),
      );

      const label =
          'Ingredients: chicken, onion powder, natural flavor, meat by-products.';
      final result = analyzer.analyze(
        id: 's-mix',
        productName: 'Mixed Risks',
        rawLabelText: label,
        pet: dog,
      );

      final hazards = result.flags
          .where((f) => f.rule.category == IngredientCategory.toxic)
          .toList();
      final sensitivities = result.flags.where((f) => f.isPetAllergyMatch).toList();
      final uncertain = result.flags
          .where((f) => f.rule.category == IngredientCategory.uncertain)
          .toList();

      expect(hazards.map((f) => f.rule.id), contains('tox_onion'));
      expect(sensitivities.map((f) => f.rule.id), contains('alg_chicken'));
      expect(
        uncertain.map((f) => f.rule.id),
        containsAll(['unc_natural_flavor', 'unc_meat_byproduct']),
      );
    });
  });
}
