import '../core/constants.dart';

class NutritionMetrics {
  const NutritionMetrics({
    this.crudeProteinPct,
    this.crudeFatPct,
    this.crudeFiberPct,
    this.moisturePct,
    this.isWetFood = false,
  });

  final double? crudeProteinPct;
  final double? crudeFatPct;
  final double? crudeFiberPct;
  final double? moisturePct;
  final bool isWetFood;

  bool get hasConfirmedProtein =>
      crudeProteinPct != null && crudeProteinPct! > 0 && crudeProteinPct! <= 100;

  bool get hasConfirmedMoisture =>
      moisturePct != null && moisturePct! >= 0 && moisturePct! < 100;

  bool get isMoistureEstimated => !hasConfirmedMoisture;

  bool get hasValidDryMatterInputs {
    if (!hasConfirmedProtein || !hasConfirmedMoisture) return false;
    return (crudeProteinPct! + moisturePct!) <= 100.0;
  }

  /// Calculates dry-matter protein % ONLY when valid confirmed protein and
  /// moisture values exist (0 < protein <= 100, 0 <= moisture < 100,
  /// protein + moisture <= 100). Never invents missing moisture.
  double? get dryMatterProteinPct {
    if (!hasValidDryMatterInputs) return null;
    final dryMatter = 100.0 - moisturePct!;
    if (dryMatter <= 0) return null;
    return (crudeProteinPct! / dryMatter) * 100.0;
  }

  /// Calculates dry-matter fat % ONLY when valid confirmed fat and moisture exist.
  double? get dryMatterFatPct {
    final fat = crudeFatPct;
    if (fat == null || fat < 0 || fat > 100 || !hasConfirmedMoisture) {
      return null;
    }
    if (fat + moisturePct! > 100.0) return null;
    final dryMatter = 100.0 - moisturePct!;
    if (dryMatter <= 0) return null;
    return (fat / dryMatter) * 100.0;
  }

  List<String> get missingNutritionFields => [
        if (!hasConfirmedProtein) 'Protein %',
        if (!hasConfirmedMoisture) 'Moisture %',
        if (crudeFatPct == null) 'Fat %',
        if (crudeFiberPct == null) 'Fiber %',
      ];

  Map<String, dynamic> toJson() => {
        'crudeProteinPct': crudeProteinPct,
        'crudeFatPct': crudeFatPct,
        'crudeFiberPct': crudeFiberPct,
        'moisturePct': moisturePct,
        'isWetFood': isWetFood,
      };

  factory NutritionMetrics.fromJson(Map<String, dynamic> json) =>
      NutritionMetrics(
        crudeProteinPct: (json['crudeProteinPct'] as num?)?.toDouble(),
        crudeFatPct: (json['crudeFatPct'] as num?)?.toDouble(),
        crudeFiberPct: (json['crudeFiberPct'] as num?)?.toDouble(),
        moisturePct: (json['moisturePct'] as num?)?.toDouble(),
        isWetFood: json['isWetFood'] as bool? ?? false,
      );
}

enum WeightUnit {
  kg('kg', 1.0),
  g('g', 0.001),
  lb('lb', 0.45359237),
  oz('oz', 0.02834952);

  const WeightUnit(this.label, this.toKgFactor);
  final String label;
  final double toKgFactor;

  double toKg(double value) => value * toKgFactor;

  static WeightUnit fromName(String? value) =>
      WeightUnit.values.firstWhere((e) => e.name == value, orElse: () => WeightUnit.kg);
}

class PriceMetrics {
  const PriceMetrics({
    required this.price,
    required this.weightKg,
    this.currency = AppConstants.defaultCurrencySymbol,
    this.originalWeight,
    this.originalUnit = WeightUnit.kg,
  });

  final double price;
  final double weightKg;
  final String currency;
  final double? originalWeight;
  final WeightUnit originalUnit;

  factory PriceMetrics.fromUnit({
    required double price,
    required double weight,
    required WeightUnit unit,
    String currency = AppConstants.defaultCurrencySymbol,
  }) {
    return PriceMetrics(
      price: price,
      weightKg: unit.toKg(weight),
      currency: currency,
      originalWeight: weight,
      originalUnit: unit,
    );
  }

  bool get isValid => price > 0 && weightKg > 0 && !price.isNaN && !weightKg.isNaN;

  double? get pricePerKg {
    if (!isValid) return null;
    return price / weightKg;
  }

  /// Cost per 100 grams of crude protein based on confirmed as-fed protein %.
  double? pricePer100gProtein(double? crudeProteinPct) {
    final perKg = pricePerKg;
    if (perKg == null ||
        crudeProteinPct == null ||
        crudeProteinPct <= 0 ||
        crudeProteinPct > 100) {
      return null;
    }
    final proteinGramsPerKg = crudeProteinPct * 10.0;
    return (perKg / proteinGramsPerKg) * 100.0;
  }

  Map<String, dynamic> toJson() => {
        'price': price,
        'weightKg': weightKg,
        'currency': currency,
        'originalWeight': originalWeight,
        'originalUnit': originalUnit.name,
      };

  factory PriceMetrics.fromJson(Map<String, dynamic> json) => PriceMetrics(
        price: (json['price'] as num?)?.toDouble() ?? 0,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? AppConstants.defaultCurrencySymbol,
        originalWeight: (json['originalWeight'] as num?)?.toDouble(),
        originalUnit: WeightUnit.fromName(json['originalUnit'] as String?),
      );
}
