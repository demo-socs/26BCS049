import '../core/constants.dart';
import '../core/ingredient_rules.dart';
import '../models/ingredient_flag.dart';
import '../models/nutrition_metrics.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import 'label_parser_service.dart';

/// Evaluates a pet food label against offline ingredient rules, pet profile,
/// species safety, and age/life-stage protein/fat guidelines.
class AnalyzerService {
  const AnalyzerService({
    this.rules = kIngredientRules,
    this.parser = const LabelParserService(),
  });

  final List<IngredientRule> rules;
  final LabelParserService parser;

  ScanRecord analyze({
    required String id,
    required String productName,
    String brand = '',
    required String rawLabelText,
    PetProfile? pet,
    Species? targetSpeciesOverride,
    LifeStage? targetLifeStageOverride,
    NutritionMetrics? nutritionOverride,
    List<String>? ingredientsOverride,
    PriceMetrics? price,
    bool isWetFood = false,
  }) {
    final parsed = parser.parse(rawLabelText, isWetFood: isWetFood);
    final ingredients = (ingredientsOverride != null &&
            ingredientsOverride.isNotEmpty)
        ? ingredientsOverride
        : parsed.ingredients;
    final species = targetSpeciesOverride ?? parsed.detectedSpecies;
    final lifeStage = (targetLifeStageOverride != null &&
            targetLifeStageOverride != LifeStage.unknown)
        ? targetLifeStageOverride
        : parsed.detectedLifeStage;
    final nutrition = nutritionOverride ?? parsed.nutrition;
    final effectiveSpecies = pet?.species ?? species;

    final flags = _matchRules(
      rawText: parsed.correctedText.isNotEmpty ? parsed.correctedText : rawLabelText,
      ingredients: ingredients,
      species: effectiveSpecies,
      petAllergies: pet?.allergies ?? const [],
    );

    final notes = <String>[];
    var score = 100;

    // 1. Ingredient rule penalties & bonuses
    var hasCritical = false;
    for (final flag in flags) {
      if (flag.isPetAllergyMatch) {
        score -= 25;
        notes.add('Contains ${flag.rule.name}, listed in ${pet?.name ?? "your pet"}’s allergies.');
        continue;
      }

      if (flag.rule.category == IngredientCategory.beneficial) {
        score += 3;
        continue;
      }

      switch (flag.rule.severity) {
        case WarningSeverity.critical:
          hasCritical = true;
          score -= 60;
        case WarningSeverity.high:
          score -= 20;
        case WarningSeverity.medium:
          score -= 10;
        case WarningSeverity.low:
          score -= 5;
        case WarningSeverity.info:
          break;
      }
    }

    // 2. Species mismatch check
    if (pet != null && species != null && pet.species != species) {
      score -= 35;
      notes.add(
        'Species mismatch: label looks formulated for ${species.label}s, '
        'but ${pet.name} is a ${pet.species.label}.',
      );
      if (pet.species == Species.cat) {
        notes.add('Dog food often lacks adequate taurine and protein required for cats.');
      }
    }

    // 3. Life stage / age suitability check
    if (pet != null &&
        lifeStage != LifeStage.unknown &&
        lifeStage != LifeStage.allStages &&
        lifeStage != pet.lifeStage) {
      score -= 15;
      notes.add(
        'Life-stage mismatch: label targets ${lifeStage.labelForSpecies(pet.species)}, '
        'while ${pet.name} is ${pet.lifeStage.labelForSpecies(pet.species)} (${pet.formattedAge}).',
      );
    }

    // 4. Dry-matter protein & fat guideline checks
    final dmProtein = nutrition.dryMatterProteinPct;
    if (effectiveSpecies != null && dmProtein != null) {
      final minProtein = _minProteinThreshold(
        effectiveSpecies,
        pet?.lifeStage ?? lifeStage,
      );
      if (dmProtein < minProtein) {
        score -= 12;
        notes.add(
          'Dry-matter protein (${dmProtein.toStringAsFixed(1)}%) is below the '
          'typical minimum (${minProtein.toStringAsFixed(1)}%) for this life stage.',
        );
      }
    }

    final dmFat = nutrition.dryMatterFatPct;
    if (effectiveSpecies != null && dmFat != null) {
      final minFat = _minFatThreshold(
        effectiveSpecies,
        pet?.lifeStage ?? lifeStage,
      );
      if (dmFat < minFat) {
        score -= 6;
        notes.add(
          'Dry-matter fat (${dmFat.toStringAsFixed(1)}%) is below the '
          'typical minimum (${minFat.toStringAsFixed(1)}%).',
        );
      }
    }

    // 5. Product type & nutritional adequacy check
    final productType = parsed.productType;
    final adequacy = parsed.adequacy;
    if (productType == ProductType.treat) {
      notes.add(
        'Classified as a Treat / Snack — not intended to replace a complete daily meal.',
      );
    } else if (productType == ProductType.supplement) {
      notes.add(
        'Classified as a Supplement — use alongside a complete diet or veterinary guidance.',
      );
    }
    if (adequacy == NutritionalAdequacy.intermittentOnly) {
      notes.add(
        'Label states intermittent or supplemental feeding only (not complete & balanced).',
      );
    } else if (adequacy == NutritionalAdequacy.unknown &&
        productType == ProductType.completeFood) {
      notes.add(
        'No AAFCO / nutritional adequacy statement spotted — verify complete & balanced status.',
      );
    }

    // 6. Taurine note for cats if not detected
    if (effectiveSpecies == Species.cat &&
        productType != ProductType.treat &&
        productType != ProductType.supplement) {
      final hasTaurine = flags.any((f) => f.rule.id == 'ben_taurine');
      if (!hasTaurine && rawLabelText.trim().isNotEmpty) {
        notes.add('Taurine was not spotted in the label text — verify it is listed for cats.');
      }
    }

    final clampedScore = score.clamp(0, 100);
    final isDataMissing = !hasCritical &&
        (ingredients.isEmpty ||
            (species == null &&
                lifeStage == LifeStage.unknown &&
                productType == ProductType.unknown &&
                adequacy == NutritionalAdequacy.unknown));
    final verdict = isDataMissing
        ? SuitabilityVerdict.unknown
        : _computeVerdict(clampedScore, hasCritical);

    return ScanRecord(
      id: id,
      productName: productName.trim().isEmpty ? 'Scanned Pet Food' : productName.trim(),
      brand: brand.trim(),
      targetSpecies: species,
      targetLifeStage: lifeStage,
      productType: productType,
      adequacy: adequacy,
      adequacyStatement: parsed.adequacyStatement,
      rawLabelText: rawLabelText,
      parsedIngredients: ingredients,
      flags: flags,
      nutrition: nutrition,
      price: price,
      suitabilityScore: clampedScore,
      suitabilityVerdict: verdict,
      notes: notes,
      evaluatedPetId: pet?.id,
      scannedAt: DateTime.now(),
    );
  }

  /// Re-evaluates an existing scan record against a different pet profile.
  ScanRecord reevaluateForPet(ScanRecord record, PetProfile? pet) {
    return analyze(
      id: record.id,
      productName: record.productName,
      brand: record.brand,
      rawLabelText: record.rawLabelText,
      pet: pet,
      targetSpeciesOverride: record.targetSpecies,
      targetLifeStageOverride: record.targetLifeStage,
      nutritionOverride: record.nutrition,
      price: record.price,
      isWetFood: record.nutrition.isWetFood,
    ).copyWith(isFavorite: record.isFavorite, scannedAt: record.scannedAt);
  }

  List<IngredientFlag> _matchRules({
    required String rawText,
    required List<String> ingredients,
    required Species? species,
    required List<String> petAllergies,
  }) {
    final searchText =
        (ingredients.isNotEmpty ? ingredients.join(' , ') : rawText).toLowerCase();
    final allergySet = petAllergies.map((a) => a.trim().toLowerCase()).toSet();

    final matches = <IngredientFlag>[];
    final seenRuleIds = <String>{};

    for (final rule in rules) {
      if (!_ruleApplies(rule, species)) continue;

      for (final alias in rule.aliases) {
        final pattern = RegExp(r'\b' + RegExp.escape(alias.toLowerCase()) + r'\b');
        if (pattern.hasMatch(searchText) && seenRuleIds.add(rule.id)) {
          final isAllergyMatch = allergySet.any(
            (allergy) =>
                allergy.isNotEmpty &&
                (rule.name.toLowerCase().contains(allergy) ||
                    rule.aliases.any((a) => a.toLowerCase().contains(allergy))),
          );
          matches.add(
            IngredientFlag(
              matchedTerm: alias,
              rule: rule,
              isPetAllergyMatch: isAllergyMatch,
            ),
          );
          break;
        }
      }
    }

    matches.sort((a, b) => b.effectiveSeverity.rank.compareTo(a.effectiveSeverity.rank));
    return matches;
  }

  bool _ruleApplies(IngredientRule rule, Species? species) {
    if (species == null || rule.appliesTo == AppliesTo.both) return true;
    return (species == Species.dog && rule.appliesTo == AppliesTo.dog) ||
        (species == Species.cat && rule.appliesTo == AppliesTo.cat);
  }

  double _minProteinThreshold(Species species, LifeStage stage) {
    if (species == Species.cat) {
      return stage == LifeStage.puppyKitten
          ? AppConstants.catKittenMinProteinDm
          : AppConstants.catAdultMinProteinDm;
    }
    return stage == LifeStage.puppyKitten
        ? AppConstants.dogPuppyMinProteinDm
        : AppConstants.dogAdultMinProteinDm;
  }

  double _minFatThreshold(Species species, LifeStage stage) {
    if (species == Species.cat) return AppConstants.catMinFatDm;
    return stage == LifeStage.puppyKitten
        ? AppConstants.dogPuppyMinFatDm
        : AppConstants.dogAdultMinFatDm;
  }

  SuitabilityVerdict _computeVerdict(int score, bool hasCritical) {
    if (hasCritical || score < 35) return SuitabilityVerdict.unsafe;
    if (score < 60) return SuitabilityVerdict.notRecommended;
    if (score < 80) return SuitabilityVerdict.caution;
    return SuitabilityVerdict.suitable;
  }
}
