import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/services/analyzer_service.dart';
import 'package:rainwater_calculator/widgets/suitability_indicator.dart';

void main() {
  const analyzer = AnalyzerService();

  testWidgets('shows Suitable with reasons and safety disclaimer',
      (tester) async {
    final dog = PetProfile(
      id: 'd1',
      name: 'Buddy',
      species: Species.dog,
      ageMonths: 24,
      weightKg: 14,
      createdAt: DateTime(2026, 1, 1),
    );
    final record = analyzer.analyze(
      id: 's1',
      productName: 'Complete Adult Dog',
      rawLabelText:
          'Adult Dog Food. Complete and balanced nutrition. '
          'Ingredients: chicken, brown rice, salmon oil. '
          'Guaranteed Analysis: Crude Protein 26%, Crude Fat 14%, Moisture 10%.',
      pet: dog,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SuitabilityIndicator(record: record, pet: dog)),
      ),
    );

    expect(find.text('Suitable'), findsOneWidget);
    expect(
      find.textContaining('never guarantees food safety'),
      findsOneWidget,
    );
    expect(find.textContaining('Matches Buddy (Dog).'), findsOneWidget);
  });

  testWidgets('shows Insufficient Data when label data is missing',
      (tester) async {
    final record = analyzer.analyze(
      id: 's2',
      productName: 'Mystery Bag',
      rawLabelText: 'Ingredients: peas, carrots.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SuitabilityIndicator(record: record, pet: null)),
      ),
    );

    expect(find.text('Insufficient Data'), findsOneWidget);
    expect(
      find.textContaining('never guarantees food safety'),
      findsOneWidget,
    );
  });

  testWidgets('shows Caution when hazards or species mismatch exist',
      (tester) async {
    final cat = PetProfile(
      id: 'c1',
      name: 'Milo',
      species: Species.cat,
      ageMonths: 30,
      weightKg: 4,
      createdAt: DateTime(2026, 1, 1),
    );
    final record = analyzer.analyze(
      id: 's3',
      productName: 'Risky Dog Bites',
      rawLabelText: 'Adult Dog Food. Ingredients: beef, onion powder.',
      pet: cat,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SuitabilityIndicator(record: record, pet: cat)),
      ),
    );

    expect(find.textContaining('Caution'), findsOneWidget);
    expect(find.textContaining('known hazard(s) flagged'), findsOneWidget);
  });
}
