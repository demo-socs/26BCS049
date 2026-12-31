import '../models/nutrition_metrics.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';

class ParsedLabel {
  const ParsedLabel({
    required this.ingredients,
    required this.nutrition,
    this.detectedSpecies,
    this.detectedLifeStage = LifeStage.unknown,
    this.detectedLifeStageText,
    this.detectedWeightKg,
    this.productType = ProductType.unknown,
    this.adequacy = NutritionalAdequacy.unknown,
    this.adequacyStatement,
    this.correctedText = '',
    this.appliedCorrections = const [],
    this.missingFields = const [],
  });

  final List<String> ingredients;
  final NutritionMetrics nutrition;
  final Species? detectedSpecies;
  final LifeStage detectedLifeStage;

  /// Raw life-stage phrase extracted from OCR text, or null if absent.
  final String? detectedLifeStageText;

  /// Pack weight in kg extracted from OCR text, or null if absent (never invented).
  final double? detectedWeightKg;

  /// Detected food category: complete food, treat, supplement, or unknown.
  final ProductType productType;

  /// Nutritional adequacy classification extracted from label statements.
  final NutritionalAdequacy adequacy;

  /// Raw adequacy statement text when detected.
  final String? adequacyStatement;

  /// OCR text after common spelling/typo normalization.
  final String correctedText;

  /// Human-readable log of automatic OCR spelling fixes applied.
  final List<String> appliedCorrections;

  /// Fields absent from OCR text so users know what to enter manually.
  final List<String> missingFields;
}

/// Offline rule-based parser converting raw OCR text into structured ingredient
/// and nutrition data. Handles common OCR spelling errors, varied separators
/// (commas, semicolons, bullets, pipes, newlines), and reports missing fields
/// without inventing values.
class LabelParserService {
  const LabelParserService();

  static const Map<String, String> _ocrTypos = {
    'ingredents': 'ingredients',
    'ingrediants': 'ingredients',
    'ingrediens': 'ingredients',
    'guaranted': 'guaranteed',
    'guarenteed': 'guaranteed',
    'analysls': 'analysis',
    'proetin': 'protein',
    'protien': 'protein',
    'proteln': 'protein',
    'crudo': 'crude',
    'moistuer': 'moisture',
    'molsture': 'moisture',
    'moistur': 'moisture',
    'flber': 'fiber',
    'flbre': 'fiber',
    'chiken': 'chicken',
    'chickn': 'chicken',
    'salomn': 'salmon',
    'saimon': 'salmon',
    'onoin': 'onion',
    'onlon': 'onion',
    'garlc': 'garlic',
    'garllc': 'garlic',
    'taurnie': 'taurine',
    'taurlne': 'taurine',
    'xyltol': 'xylitol',
    'xylitoi': 'xylitol',
    'carrageenon': 'carrageenan',
    'tocopherois': 'tocopherols',
    'puppie': 'puppy',
    'kittn': 'kitten',
    'aduit': 'adult',
    'senlor': 'senior',
  };

  ParsedLabel parse(String rawText, {bool isWetFood = false}) {
    final (corrected, corrections) = normalizeOcrText(rawText);
    final normalized = corrected.replaceAll(RegExp(r'\s+'), ' ').trim();
    final lower = normalized.toLowerCase();
    final (stage, stageText) = _detectLifeStage(normalized, lower);
    final ingredients = extractIngredients(corrected);
    final protein = _extractPercent(lower, ['crude protein', 'protein']);
    final fat = _extractPercent(lower, ['crude fat', 'fat']);
    final fiber = _extractPercent(
      lower,
      ['crude fiber', 'crude fibre', 'fiber', 'fibre'],
    );
    final moisture = _extractPercent(lower, ['moisture']);
    final weightKg = extractWeightKg(lower);
    final (adequacy, adequacyStatement) = _detectAdequacy(normalized, lower);
    final productType = _detectProductType(lower, adequacy);

    final missing = <String>[
      if (ingredients.isEmpty) 'Ingredients',
      if (protein == null) 'Protein %',
      if (moisture == null) 'Moisture %',
      if (weightKg == null) 'Weight',
      if (stage == LifeStage.unknown) 'Life stage',
      if (productType == ProductType.unknown) 'Product type',
    ];

    return ParsedLabel(
      ingredients: ingredients,
      nutrition: NutritionMetrics(
        crudeProteinPct: protein,
        crudeFatPct: fat,
        crudeFiberPct: fiber,
        moisturePct: moisture,
        isWetFood: isWetFood || lower.contains('wet food') || lower.contains('gravy'),
      ),
      detectedSpecies: _detectSpecies(lower),
      detectedLifeStage: stage,
      detectedLifeStageText: stageText,
      detectedWeightKg: weightKg,
      productType: productType,
      adequacy: adequacy,
      adequacyStatement: adequacyStatement,
      correctedText: corrected,
      appliedCorrections: corrections,
      missingFields: missing,
    );
  }

  /// Fixes frequent OCR spelling errors and normalizes bullet separators.
  (String, List<String>) normalizeOcrText(String rawText) {
    if (rawText.trim().isEmpty) return ('', const []);
    var text = rawText
        .replaceAll('•', ',')
        .replaceAll('·', ',')
        .replaceAll('|', ',')
        .replaceAll('–', '-')
        .replaceAll('—', '-');

    final applied = <String>[];
    for (final entry in _ocrTypos.entries) {
      final regex = RegExp(r'\b' + RegExp.escape(entry.key) + r'\b',
          caseSensitive: false);
      if (regex.hasMatch(text)) {
        text = text.replaceAllMapped(regex, (m) {
          final original = m.group(0) ?? entry.key;
          if (original[0] == original[0].toUpperCase()) {
            return entry.value[0].toUpperCase() + entry.value.substring(1);
          }
          return entry.value;
        });
        applied.add('${entry.key} → ${entry.value}');
      }
    }
    return (text, applied);
  }

  /// Splits raw ingredient text across commas, semicolons, bullets, pipes, and
  /// newlines while keeping parenthetical sub-ingredients intact.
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

    final tokens = <String>[];
    final buffer = StringBuffer();
    var parenDepth = 0;

    for (var i = 0; i < section.length; i++) {
      final ch = section[i];
      if (ch == '(') {
        parenDepth++;
        buffer.write(ch);
      } else if (ch == ')') {
        if (parenDepth > 0) parenDepth--;
        buffer.write(ch);
      } else if (parenDepth == 0 &&
          (ch == ',' || ch == ';' || ch == '\n' || ch == '•' || ch == '·' || ch == '|' || ch == '/')) {
        _commitToken(buffer, tokens);
      } else {
        buffer.write(ch);
      }
    }
    _commitToken(buffer, tokens);

    // De-duplicate preserving order
    final seen = <String>{};
    return tokens.where((t) => seen.add(t.toLowerCase())).toList();
  }

  void _commitToken(StringBuffer buffer, List<String> tokens) {
    final cleaned = buffer
        .toString()
        .trim()
        .replaceAll(RegExp(r'^[\-\*\.\s]+'), '')
        .replaceAll(RegExp(r'[\.\s]+$'), '')
        .trim();
    buffer.clear();
    if (cleaned.length >= 2) {
      tokens.add(cleaned);
    }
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

  (NutritionalAdequacy, String?) _detectAdequacy(
    String original,
    String lowerText,
  ) {
    final intermittent = RegExp(
      r'for\s+intermittent\s+or\s+supplemental\s+feeding(?:\s+only)?',
      caseSensitive: false,
    ).firstMatch(original);
    if (intermittent != null) {
      return (NutritionalAdequacy.intermittentOnly, intermittent.group(0));
    }
    if (lowerText.contains('intermittent') ||
        lowerText.contains('supplemental feeding')) {
      return (
        NutritionalAdequacy.intermittentOnly,
        'Intermittent or supplemental feeding statement detected.',
      );
    }

    final aafcoComplete = RegExp(
      r'(?:complete\s+and\s+balanced|formulated\s+to\s+meet\s+aafco[^\.]{0,80})',
      caseSensitive: false,
    ).firstMatch(original);
    if (aafcoComplete != null) {
      return (NutritionalAdequacy.completeAndBalanced, aafcoComplete.group(0));
    }
    return (NutritionalAdequacy.unknown, null);
  }

  ProductType _detectProductType(
    String lowerText,
    NutritionalAdequacy adequacy,
  ) {
    if (RegExp(r'\b(supplement|vitamin chews?|probiotic powder|joint chew|topper)\b')
        .hasMatch(lowerText)) {
      return ProductType.supplement;
    }
    if (RegExp(r'\b(treats?|snacks?|biscuits?|rewards?|training bites?|dental chew)\b')
        .hasMatch(lowerText)) {
      return ProductType.treat;
    }
    if (adequacy == NutritionalAdequacy.completeAndBalanced ||
        RegExp(r'\b(complete\s+(?:food|diet|nutrition|puppy|kitten|adult|senior)|daily\s+meal)\b')
            .hasMatch(lowerText)) {
      return ProductType.completeFood;
    }
    return ProductType.unknown;
  }
}
