import '../models/nutrition_metrics.dart';
import '../models/pet_profile.dart';

class ParsedLabel {
  const ParsedLabel({
    required this.ingredients,
    required this.nutrition,
    this.detectedSpecies,
    this.detectedLifeStage = LifeStage.unknown,
    this.detectedLifeStageText,
    this.detectedWeightKg,
  });

  final List<String> ingredients;
  final NutritionMetrics nutrition;
  final Species? detectedSpecies;
  final LifeStage detectedLifeStage;

  /// Raw life-stage phrase extracted from OCR text, or null if absent.
  final String? detectedLifeStageText;

  /// Pack weight in kg extracted from OCR text, or null if absent (never invented).
  final double? detectedWeightKg;
}

/// Offline rule-based parser for pet food ingredient labels and guaranteed analysis.
/// Extracts ingredients, protein %, moisture %, fat %, fiber %, pack weight,
/// species, and life-stage text strictly from present values without inventing
/// missing numbers.
class LabelParserService {
  const LabelParserService();

  ParsedLabel parse(String rawText, {bool isWetFood = false}) {
    final normalized = rawText.replaceAll('\n', ' ').trim();
    final lower = normalized.toLowerCase();
    final (stage, stageText) = _detectLifeStage(normalized, lower);

    return ParsedLabel(
      ingredients: extractIngredients(normalized),
      nutrition: NutritionMetrics(
        crudeProteinPct: _extractPercent(lower, ['crude protein', 'protein']),
        crudeFatPct: _extractPercent(lower, ['crude fat', 'fat']),
        crudeFiberPct: _extractPercent(
          lower,
          ['crude fiber', 'crude fibre', 'fiber', 'fibre'],
        ),
        moisturePct: _extractPercent(lower, ['moisture']),
        isWetFood: isWetFood || lower.contains('wet food') || lower.contains('gravy'),
      ),
      detectedSpecies: _detectSpecies(lower),
      detectedLifeStage: stage,
      detectedLifeStageText: stageText,
      detectedWeightKg: extractWeightKg(lower),
    );
  }

  List<String> extractIngredients(String rawText) {
    if (rawText.trim().isEmpty) return const [];

    var section = rawText;
    final startMatch =
        RegExp(r'ingredients?\s*[:\-]', caseSensitive: false).firstMatch(section);
    if (startMatch != null) {
      section = section.substring(startMatch.end);
    }

    final stopMatch = RegExp(
      r'(guaranteed analysis|nutritional info|feeding guide|calories|metabolizable|net\s*(?:wt|weight))',
      caseSensitive: false,
    ).firstMatch(section);
    if (stopMatch != null) {
      section = section.substring(0, stopMatch.start);
    }

    final parts = section
        .split(RegExp(r'[,;\n]+'))
        .map((s) => s.trim().replaceAll(RegExp(r'\.+$'), '').trim())
        .where((s) => s.length >= 2)
        .toList();

    return parts;
  }

  /// Extracts pack weight in kilograms from text like "Net Wt 3 kg", "85 g", "4.4 lb".
  /// Returns null when no weight is present.
  double? extractWeightKg(String lowerText) {
    if (lowerText.trim().isEmpty) return null;

    final match = RegExp(
      r'(?:net\s*(?:wt|weight)\.?\s*[:\-]?\s*)?(\d+(?:\.\d+)?)\s*(kg|kgs|kilograms?|g|gm|gms|grams?|lbs?|pounds?|oz)\b',
      caseSensitive: false,
    ).firstMatch(lowerText);

    if (match == null) return null;
    final value = double.tryParse(match.group(1) ?? '');
    if (value == null || value <= 0) return null;

    final unit = (match.group(2) ?? '').toLowerCase();
    if (unit.startsWith('kg') || unit.startsWith('kilo')) {
      return value;
    }
    if (unit.startsWith('g')) {
      return value / 1000.0;
    }
    if (unit.startsWith('lb') || unit.startsWith('pound')) {
      return value * 0.45359237;
    }
    if (unit == 'oz') {
      return value * 0.02834952;
    }
    return null;
  }

  double? _extractPercent(String lowerText, List<String> keywords) {
    for (final kw in keywords) {
      final escaped = RegExp.escape(kw);
      final match = RegExp(
        '$escaped[^0-9]{0,20}(\\d+(?:\\.\\d+)?)\\s*%',
        caseSensitive: false,
      ).firstMatch(lowerText);
      if (match != null) {
        final value = double.tryParse(match.group(1) ?? '');
        if (value != null && value >= 0 && value <= 100) {
          return value;
        }
      }
    }
    return null;
  }

  Species? _detectSpecies(String lowerText) {
    final mentionsDog =
        RegExp(r'\b(dog|dogs|puppy|puppies|canine)\b').hasMatch(lowerText);
    final mentionsCat =
        RegExp(r'\b(cat|cats|kitten|kittens|feline)\b').hasMatch(lowerText);
    if (mentionsDog && !mentionsCat) return Species.dog;
    if (mentionsCat && !mentionsDog) return Species.cat;
    return null;
  }

  (LifeStage, String?) _detectLifeStage(String original, String lowerText) {
    final allStages = RegExp(r'all life stages', caseSensitive: false)
        .firstMatch(original);
    if (allStages != null) {
      return (LifeStage.allStages, allStages.group(0));
    }
    final growth = RegExp(
      r'\b(puppy|puppies|kitten|kittens|growth)\b',
      caseSensitive: false,
    ).firstMatch(original);
    if (growth != null) {
      return (LifeStage.puppyKitten, growth.group(0));
    }
    final senior = RegExp(
      r'\b(senior|mature|7\+|10\+)\b',
      caseSensitive: false,
    ).firstMatch(original);
    if (senior != null) {
      return (LifeStage.senior, senior.group(0));
    }
    final adult = RegExp(
      r'\b(adult|maintenance)\b',
      caseSensitive: false,
    ).firstMatch(original);
    if (adult != null) {
      return (LifeStage.adult, adult.group(0));
    }
    return (LifeStage.unknown, null);
  }
}
