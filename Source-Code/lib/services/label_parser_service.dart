import '../models/nutrition_metrics.dart';
import '../models/pet_profile.dart';

class ParsedLabel {
  const ParsedLabel({
    required this.ingredients,
    required this.nutrition,
    this.detectedSpecies,
    this.detectedLifeStage = LifeStage.unknown,
  });

  final List<String> ingredients;
  final NutritionMetrics nutrition;
  final Species? detectedSpecies;
  final LifeStage detectedLifeStage;
}

/// Offline rule-based parser for pet food ingredient labels and guaranteed analysis.
class LabelParserService {
  const LabelParserService();

  ParsedLabel parse(String rawText, {bool isWetFood = false}) {
    final normalized = rawText.replaceAll('\n', ' ').trim();
    final lower = normalized.toLowerCase();

    return ParsedLabel(
      ingredients: extractIngredients(normalized),
      nutrition: NutritionMetrics(
        crudeProteinPct: _extractPercent(lower, ['crude protein', 'protein']),
        crudeFatPct: _extractPercent(lower, ['crude fat', 'fat']),
        crudeFiberPct: _extractPercent(lower, ['crude fiber', 'crude fibre', 'fiber', 'fibre']),
        moisturePct: _extractPercent(lower, ['moisture']),
        isWetFood: isWetFood || lower.contains('wet food') || lower.contains('gravy'),
      ),
      detectedSpecies: _detectSpecies(lower),
      detectedLifeStage: _detectLifeStage(lower),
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
      r'(guaranteed analysis|nutritional info|feeding guide|calories|metabolizable)',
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

  LifeStage _detectLifeStage(String lowerText) {
    if (lowerText.contains('all life stages')) return LifeStage.allStages;
    if (RegExp(r'\b(puppy|puppies|kitten|kittens|growth)\b').hasMatch(lowerText)) {
      return LifeStage.puppyKitten;
    }
    if (RegExp(r'\b(senior|mature|7\+|10\+)\b').hasMatch(lowerText)) {
      return LifeStage.senior;
    }
    if (RegExp(r'\b(adult|maintenance)\b').hasMatch(lowerText)) {
      return LifeStage.adult;
    }
    return LifeStage.unknown;
  }
}
