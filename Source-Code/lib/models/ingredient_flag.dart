enum IngredientCategory {
  toxic('Known Hazard'),
  allergen('Sensitivity / Allergen'),
  additive('Additive'),
  filler('Filler'),
  uncertain('Uncertain'),
  beneficial('Beneficial');

  const IngredientCategory(this.label);
  final String label;

  static IngredientCategory fromName(String? value) =>
      IngredientCategory.values.firstWhere(
        (e) => e.name == value,
        orElse: () => IngredientCategory.filler,
      );
}

enum WarningSeverity {
  critical('Toxic', 4),
  high('High Risk', 3),
  medium('Caution', 2),
  low('Mild', 1),
  info('Info', 0);

  const WarningSeverity(this.label, this.rank);
  final String label;
  final int rank;

  static WarningSeverity fromName(String? value) =>
      WarningSeverity.values.firstWhere(
        (e) => e.name == value,
        orElse: () => WarningSeverity.info,
      );
}

enum AppliesTo {
  both('Dogs & Cats'),
  dog('Dogs'),
  cat('Cats');

  const AppliesTo(this.label);
  final String label;

  static AppliesTo fromName(String? value) =>
      AppliesTo.values.firstWhere((e) => e.name == value, orElse: () => AppliesTo.both);
}

class IngredientRule {
  const IngredientRule({
    required this.id,
    required this.name,
    required this.aliases,
    required this.category,
    required this.severity,
    required this.appliesTo,
    required this.summary,
    required this.recommendation,
    this.source = 'General Veterinary & AAFCO Reference',
  });

  final String id;
  final String name;
  final List<String> aliases;
  final IngredientCategory category;
  final WarningSeverity severity;
  final AppliesTo appliesTo;
  final String summary;
  final String recommendation;
  final String source;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'aliases': aliases,
        'category': category.name,
        'severity': severity.name,
        'appliesTo': appliesTo.name,
        'summary': summary,
        'recommendation': recommendation,
        'source': source,
      };

  factory IngredientRule.fromJson(Map<String, dynamic> json) => IngredientRule(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        aliases: (json['aliases'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        category: IngredientCategory.fromName(json['category'] as String?),
        severity: WarningSeverity.fromName(json['severity'] as String?),
        appliesTo: AppliesTo.fromName(json['appliesTo'] as String?),
        summary: json['summary'] as String? ?? '',
        recommendation: json['recommendation'] as String? ?? '',
        source: json['source'] as String? ??
            'General Veterinary & AAFCO Reference',
      );
}

class IngredientFlag {
  const IngredientFlag({
    required this.matchedTerm,
    required this.rule,
    this.isPetAllergyMatch = false,
  });

  final String matchedTerm;
  final IngredientRule rule;
  final bool isPetAllergyMatch;

  WarningSeverity get effectiveSeverity =>
      isPetAllergyMatch && rule.severity.rank < WarningSeverity.high.rank
          ? WarningSeverity.high
          : rule.severity;

  Map<String, dynamic> toJson() => {
        'matchedTerm': matchedTerm,
        'rule': rule.toJson(),
        'isPetAllergyMatch': isPetAllergyMatch,
      };

  factory IngredientFlag.fromJson(Map<String, dynamic> json) => IngredientFlag(
        matchedTerm: json['matchedTerm'] as String? ?? '',
        rule: IngredientRule.fromJson(
          (json['rule'] as Map<String, dynamic>?) ?? const {},
        ),
        isPetAllergyMatch: json['isPetAllergyMatch'] as bool? ?? false,
      );
}
