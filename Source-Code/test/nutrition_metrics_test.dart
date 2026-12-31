import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/nutrition_metrics.dart';

void main() {
  group('NutritionMetrics strict validation', () {
    test('calculates dry-matter protein when confirmed protein and moisture are valid',
        () {
      const m = NutritionMetrics(crudeProteinPct: 27, moisturePct: 10);
      expect(m.hasConfirmedProtein, true);
      expect(m.hasConfirmedMoisture, true);
      expect(m.hasValidDryMatterInputs, true);
      expect(m.dryMatterProteinPct, closeTo(30.0, 0.01));
    });

    test('returns null when moisture is missing instead of inventing defaults', () {
      const m = NutritionMetrics(crudeProteinPct: 28, isWetFood: false);
      expect(m.hasConfirmedProtein, true);
      expect(m.hasConfirmedMoisture, false);
      expect(m.dryMatterProteinPct, isNull);
      expect(m.missingNutritionFields, contains('Moisture %'));
    });

    test('returns null for physically impossible values (protein + moisture > 100 or moisture >= 100)',
        () {
      const over100 = NutritionMetrics(crudeProteinPct: 40, moisturePct: 70);
      expect(over100.dryMatterProteinPct, isNull);

      const moisture100 = NutritionMetrics(crudeProteinPct: 10, moisturePct: 100);
      expect(moisture100.dryMatterProteinPct, isNull);
    });
  });
}
