import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/nutrition_metrics.dart';

void main() {
  group('PriceMetrics unit & currency conversions', () {
    test('converts grams, pounds, and ounces to price per kg', () {
      final grams = PriceMetrics.fromUnit(
        price: 100,
        weight: 250,
        unit: WeightUnit.g,
        currency: '₹',
      );
      expect(grams.weightKg, closeTo(0.25, 0.0001));
      expect(grams.pricePerKg, closeTo(400.0, 0.01));
      expect(grams.currency, '₹');

      final pounds = PriceMetrics.fromUnit(
        price: 20,
        weight: 4,
        unit: WeightUnit.lb,
        currency: r'$',
      );
      expect(pounds.weightKg, closeTo(1.81437, 0.001));
      expect(pounds.pricePerKg, closeTo(11.02, 0.05));
      expect(pounds.currency, r'$');

      final oz = PriceMetrics.fromUnit(
        price: 2.5,
        weight: 10,
        unit: WeightUnit.oz,
        currency: '€',
      );
      expect(oz.weightKg, closeTo(0.2835, 0.001));
      expect(oz.pricePerKg, closeTo(8.82, 0.05));
    });

    test('returns null for missing or non-positive price or weight', () {
      const zeroPrice = PriceMetrics(price: 0, weightKg: 2);
      expect(zeroPrice.isValid, false);
      expect(zeroPrice.pricePerKg, isNull);
      expect(zeroPrice.pricePer100gProtein(28), isNull);

      const zeroWeight = PriceMetrics(price: 500, weightKg: 0);
      expect(zeroWeight.isValid, false);
      expect(zeroWeight.pricePerKg, isNull);
    });

    test('round-trips currency, originalWeight, and originalUnit in JSON', () {
      final original = PriceMetrics.fromUnit(
        price: 45,
        weight: 85,
        unit: WeightUnit.g,
        currency: '£',
      );
      final restored = PriceMetrics.fromJson(original.toJson());
      expect(restored.currency, '£');
      expect(restored.originalWeight, 85);
      expect(restored.originalUnit, WeightUnit.g);
      expect(restored.pricePerKg, closeTo(original.pricePerKg!, 0.01));
    });
  });
}
