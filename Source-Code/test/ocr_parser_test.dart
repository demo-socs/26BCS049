import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/services/label_parser_service.dart';
import 'package:rainwater_calculator/services/ocr_service.dart';

class _FakeOcrEngine implements OcrEngine {
  const _FakeOcrEngine(this.text);

  final String text;

  @override
  bool get isSupportedOnCurrentPlatform => true;

  @override
  Future<OcrResult> recognizeText(String imagePath) async =>
      OcrResult.success(text);
}

void main() {
  const parser = LabelParserService();

  group('LabelParserService OCR extraction', () {
    test('extracts ingredients, protein, moisture, weight, and life-stage text',
        () {
      const sample =
          'Complete Puppy Formula. Net Wt 2.5 kg. '
          'Ingredients: Deboned chicken, brown rice, salmon oil, mixed tocopherols. '
          'Guaranteed Analysis: Crude Protein 28.5%, Crude Fat 15%, Moisture 9.5%.';

      final parsed = parser.parse(sample);
      expect(parsed.ingredients, [
        'Deboned chicken',
        'brown rice',
        'salmon oil',
        'mixed tocopherols',
      ]);
      expect(parsed.nutrition.crudeProteinPct, 28.5);
      expect(parsed.nutrition.moisturePct, 9.5);
      expect(parsed.detectedWeightKg, closeTo(2.5, 0.001));
      expect(parsed.detectedLifeStage, LifeStage.puppyKitten);
      expect(parsed.detectedLifeStageText, 'Puppy');
      expect(parsed.detectedSpecies, Species.dog);
    });

    test('converts gram and pound weights accurately', () {
      expect(parser.extractWeightKg('net wt. 85 g pouch'), closeTo(0.085, 0.0001));
      expect(parser.extractWeightKg('pack size 1500g'), closeTo(1.5, 0.001));
      expect(parser.extractWeightKg('bag 4 lb'), closeTo(1.814, 0.01));
    });

    test('does not invent missing protein, moisture, weight, or life stage', () {
      const sparse = 'Ingredients: Salmon, peas, carrots.';
      final parsed = parser.parse(sparse);

      expect(parsed.ingredients, ['Salmon', 'peas', 'carrots']);
      expect(parsed.nutrition.crudeProteinPct, isNull);
      expect(parsed.nutrition.moisturePct, isNull);
      expect(parsed.detectedWeightKg, isNull);
      expect(parsed.detectedLifeStage, LifeStage.unknown);
      expect(parsed.detectedLifeStageText, isNull);
      expect(parsed.detectedSpecies, isNull);
      expect(
        parsed.missingFields,
        containsAll(['Protein %', 'Moisture %', 'Weight', 'Life stage']),
      );
    });

    test('fixes common OCR spelling errors and varied separators', () {
      const noisy =
          'Complete and balanced Aduit Dog Food • Net Wt 3 kg\n'
          'Ingredents: Chiken | brown rice; salomn oil • vitamins (vitamin E, zinc) / onoin powder.\n'
          'Guaranted Analysls: Crudo Proetin 26%, Moistuer 10%.';

      final parsed = parser.parse(noisy);
      expect(parsed.appliedCorrections, isNotEmpty);
      expect(parsed.ingredients, contains('Chicken'));
      expect(parsed.ingredients, contains('salmon oil'));
      expect(parsed.ingredients, contains('vitamins (vitamin E, zinc)'));
      expect(parsed.ingredients, contains('onion powder'));
      expect(parsed.nutrition.crudeProteinPct, 26);
      expect(parsed.nutrition.moisturePct, 10);
      expect(parsed.detectedLifeStageText, 'Adult');
      expect(parsed.missingFields, isEmpty);
    });
  });

  group('OcrService', () {
    test('returns extracted text from configured OCR engine', () async {
      final service = OcrService(
        engine: const _FakeOcrEngine('Ingredients: chicken, rice. Net Wt 1 kg.'),
      );
      expect(service.isCameraOcrAvailable, true);
      final result = await service.extractTextFromImage('/tmp/label.jpg');
      expect(result.isSuccess, true);
      expect(result.text, contains('chicken'));
    });

    test('rejects empty image path safely', () async {
      final service = OcrService(engine: const ManualFallbackOcrEngine());
      final result = await service.extractTextFromImage('   ');
      expect(result.isSuccess, false);
      expect(result.errorMessage, isNotNull);
    });
  });
}
