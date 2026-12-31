import 'ingredient_flag.dart';
import 'nutrition_metrics.dart';
import 'pet_profile.dart';

enum ProductType {
  completeFood('Complete Food'),
  treat('Treat / Snack'),
  supplement('Supplement'),
  unknown('Unknown Type');

  const ProductType(this.label);
  final String label;

  static ProductType fromName(String? value) => ProductType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => ProductType.unknown,
      );
}

enum NutritionalAdequacy {
  completeAndBalanced('Complete & Balanced'),
  intermittentOnly('Intermittent / Supplemental'),
  unknown('Not Stated / Unknown');

  const NutritionalAdequacy(this.label);
  final String label;

  static NutritionalAdequacy fromName(String? value) =>
      NutritionalAdequacy.values.firstWhere(
        (e) => e.name == value,
        orElse: () => NutritionalAdequacy.unknown,
      );
}

enum SuitabilityVerdict {
  suitable('Suitable'),
  caution('Caution'),
  notRecommended('Not Recommended'),
  unsafe('Unsafe'),
  unknown('Unknown');

  const SuitabilityVerdict(this.label);
  final String label;

  static SuitabilityVerdict fromName(String? value) =>
      SuitabilityVerdict.values.firstWhere(
        (e) => e.name == value,
        orElse: () => SuitabilityVerdict.unknown,
      );
}

class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.productName,
    this.brand = '',
    this.targetSpecies,
    this.targetLifeStage = LifeStage.unknown,
    this.productType = ProductType.unknown,
    this.adequacy = NutritionalAdequacy.unknown,
    this.adequacyStatement,
    required this.rawLabelText,
    required this.parsedIngredients,
    required this.flags,
    required this.nutrition,
    this.price,
    required this.suitabilityScore,
    required this.suitabilityVerdict,
    this.notes = const [],
    this.evaluatedPetId,
    this.isFavorite = false,
    required this.scannedAt,
  });

  final String id;
  final String productName;
  final String brand;
  final Species? targetSpecies;
  final LifeStage targetLifeStage;
  final ProductType productType;
  final NutritionalAdequacy adequacy;
  final String? adequacyStatement;
  final String rawLabelText;
  final List<String> parsedIngredients;
  final List<IngredientFlag> flags;
  final NutritionMetrics nutrition;
  final PriceMetrics? price;
  final int suitabilityScore;
  final SuitabilityVerdict suitabilityVerdict;
  final List<String> notes;
  final String? evaluatedPetId;
  final bool isFavorite;
  final DateTime scannedAt;

  int get warningCount => flags
      .where((f) =>
          f.rule.category != IngredientCategory.beneficial &&
          f.effectiveSeverity.rank >= WarningSeverity.low.rank)
      .length;

  int get criticalCount => flags
      .where((f) => f.effectiveSeverity == WarningSeverity.critical)
      .length;

  ScanRecord copyWith({
    String? id,
    String? productName,
    String? brand,
    Species? targetSpecies,
    LifeStage? targetLifeStage,
    ProductType? productType,
    NutritionalAdequacy? adequacy,
    String? adequacyStatement,
    String? rawLabelText,
    List<String>? parsedIngredients,
    List<IngredientFlag>? flags,
    NutritionMetrics? nutrition,
    PriceMetrics? price,
    int? suitabilityScore,
    SuitabilityVerdict? suitabilityVerdict,
    List<String>? notes,
    String? evaluatedPetId,
    bool? isFavorite,
    DateTime? scannedAt,
  }) {
    return ScanRecord(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      brand: brand ?? this.brand,
      targetSpecies: targetSpecies ?? this.targetSpecies,
      targetLifeStage: targetLifeStage ?? this.targetLifeStage,
      productType: productType ?? this.productType,
      adequacy: adequacy ?? this.adequacy,
      adequacyStatement: adequacyStatement ?? this.adequacyStatement,
      rawLabelText: rawLabelText ?? this.rawLabelText,
      parsedIngredients: parsedIngredients ?? this.parsedIngredients,
      flags: flags ?? this.flags,
      nutrition: nutrition ?? this.nutrition,
      price: price ?? this.price,
      suitabilityScore: suitabilityScore ?? this.suitabilityScore,
      suitabilityVerdict: suitabilityVerdict ?? this.suitabilityVerdict,
      notes: notes ?? this.notes,
      evaluatedPetId: evaluatedPetId ?? this.evaluatedPetId,
      isFavorite: isFavorite ?? this.isFavorite,
      scannedAt: scannedAt ?? this.scannedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productName': productName,
        'brand': brand,
        'targetSpecies': targetSpecies?.name,
        'targetLifeStage': targetLifeStage.name,
        'productType': productType.name,
        'adequacy': adequacy.name,
        'adequacyStatement': adequacyStatement,
        'rawLabelText': rawLabelText,
        'parsedIngredients': parsedIngredients,
        'flags': flags.map((e) => e.toJson()).toList(),
        'nutrition': nutrition.toJson(),
        'price': price?.toJson(),
        'suitabilityScore': suitabilityScore,
        'suitabilityVerdict': suitabilityVerdict.name,
        'notes': notes,
        'evaluatedPetId': evaluatedPetId,
        'isFavorite': isFavorite,
        'scannedAt': scannedAt.toIso8601String(),
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
        id: json['id'] as String? ?? '',
        productName: json['productName'] as String? ?? 'Unnamed Product',
        brand: json['brand'] as String? ?? '',
        targetSpecies: json['targetSpecies'] == null
            ? null
            : Species.fromName(json['targetSpecies'] as String?),
        targetLifeStage: LifeStage.fromName(json['targetLifeStage'] as String?),
        productType: ProductType.fromName(json['productType'] as String?),
        adequacy: NutritionalAdequacy.fromName(json['adequacy'] as String?),
        adequacyStatement: json['adequacyStatement'] as String?,
        rawLabelText: json['rawLabelText'] as String? ?? '',
        parsedIngredients: (json['parsedIngredients'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        flags: (json['flags'] as List<dynamic>?)
                ?.map((e) => IngredientFlag.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        nutrition: NutritionMetrics.fromJson(
          (json['nutrition'] as Map<String, dynamic>?) ?? const {},
        ),
        price: json['price'] == null
            ? null
            : PriceMetrics.fromJson(json['price'] as Map<String, dynamic>),
        suitabilityScore: (json['suitabilityScore'] as num?)?.toInt() ?? 0,
        suitabilityVerdict:
            SuitabilityVerdict.fromName(json['suitabilityVerdict'] as String?),
        notes: (json['notes'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        evaluatedPetId: json['evaluatedPetId'] as String?,
        isFavorite: json['isFavorite'] as bool? ?? false,
        scannedAt: DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
