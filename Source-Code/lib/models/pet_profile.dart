enum Species {
  dog('Dog'),
  cat('Cat');

  const Species(this.label);
  final String label;

  static Species fromName(String? value) =>
      Species.values.firstWhere((e) => e.name == value, orElse: () => Species.dog);
}

enum LifeStage {
  puppyKitten('Puppy / Kitten'),
  adult('Adult'),
  senior('Senior'),
  allStages('All Life Stages'),
  unknown('Unknown');

  const LifeStage(this.label);
  final String label;

  String labelForSpecies(Species species) {
    if (this == LifeStage.puppyKitten) {
      return species == Species.cat ? 'Kitten' : 'Puppy';
    }
    return label;
  }

  static LifeStage fromName(String? value) =>
      LifeStage.values.firstWhere((e) => e.name == value, orElse: () => LifeStage.unknown);
}

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.ageMonths,
    required this.weightKg,
    this.breed = '',
    this.allergies = const [],
    this.healthNotes = '',
    this.isActive = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final Species species;
  final String breed;
  final int ageMonths;
  final double weightKg;
  final List<String> allergies;
  final String healthNotes;
  final bool isActive;
  final DateTime createdAt;

  /// Automatically computes life stage from species and age in months.
  LifeStage get lifeStage {
    if (ageMonths < 12) return LifeStage.puppyKitten;
    final seniorThreshold = species == Species.cat ? 120 : 84;
    if (ageMonths >= seniorThreshold) return LifeStage.senior;
    return LifeStage.adult;
  }

  String get formattedAge {
    if (ageMonths < 12) {
      return '$ageMonths ${ageMonths == 1 ? 'mo' : 'mos'}';
    }
    final years = ageMonths ~/ 12;
    final months = ageMonths % 12;
    if (months == 0) return '$years ${years == 1 ? 'yr' : 'yrs'}';
    return '$years yr $months mo';
  }

  PetProfile copyWith({
    String? id,
    String? name,
    Species? species,
    String? breed,
    int? ageMonths,
    double? weightKg,
    List<String>? allergies,
    String? healthNotes,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return PetProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      ageMonths: ageMonths ?? this.ageMonths,
      weightKg: weightKg ?? this.weightKg,
      allergies: allergies ?? this.allergies,
      healthNotes: healthNotes ?? this.healthNotes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species.name,
        'breed': breed,
        'ageMonths': ageMonths,
        'weightKg': weightKg,
        'allergies': allergies,
        'healthNotes': healthNotes,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PetProfile.fromJson(Map<String, dynamic> json) => PetProfile(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'My Pet',
        species: Species.fromName(json['species'] as String?),
        breed: json['breed'] as String? ?? '',
        ageMonths: (json['ageMonths'] as num?)?.toInt() ?? 12,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 5.0,
        allergies: (json['allergies'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        healthNotes: json['healthNotes'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
