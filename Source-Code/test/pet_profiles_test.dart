import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/pet_profile.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/pet_form_screen.dart';
import 'package:rainwater_calculator/screens/pets_screen.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('creates dog profile with custom sensitivity and persists locally',
      (tester) async {
    final storage = await LocalStorageService.create();
    final state = AppState(storage: storage);
    await state.load();

    await tester.pumpWidget(
      MaterialApp(home: PetFormScreen(appState: state)),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pet name *'),
      'Rocky',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Age (months) *'),
      '8',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight (kg) *'),
      '9.5',
    );

    final customField = find.widgetWithText(TextField, 'Add custom sensitivity');
    await tester.ensureVisible(customField);
    await tester.pumpAndSettle();
    await tester.enterText(customField, 'turkey');

    final addButton = find.widgetWithText(FilledButton, 'Add');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.text('Turkey'), findsOneWidget);

    final createButton = find.widgetWithText(FilledButton, 'Create profile');
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    final saved = storage.loadPets();
    expect(saved.length, 1);
    expect(saved.first.name, 'Rocky');
    expect(saved.first.species, Species.dog);
    expect(saved.first.lifeStage, LifeStage.puppyKitten);
    expect(saved.first.weightKg, 9.5);
    expect(saved.first.allergies, contains('Turkey'));
  });

  testWidgets('renders saved cat profile with life stage, weight, and sensitivities',
      (tester) async {
    final storage = await LocalStorageService.create();
    final state = AppState(storage: storage);
    await state.upsertPet(
      PetProfile(
        id: 'cat-1',
        name: 'Misty',
        species: Species.cat,
        ageMonths: 132,
        weightKg: 4.1,
        allergies: const ['Chicken', 'Pea protein'],
        healthNotes: 'Prefers wet food',
        isActive: true,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: PetsScreen(appState: state)),
    );

    expect(find.text('Misty'), findsOneWidget);
    expect(find.textContaining('Senior'), findsOneWidget);
    expect(find.textContaining('4.1 kg'), findsOneWidget);
    expect(find.text('Sensitivity: Chicken'), findsOneWidget);
    expect(find.text('Sensitivity: Pea protein'), findsOneWidget);
    expect(find.text('Notes: Prefers wet food'), findsOneWidget);
  });
}
