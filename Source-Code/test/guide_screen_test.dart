import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/screens/guide_screen.dart';

void main() {
  testWidgets(
      'displays simple explanations, vet disclaimer, and suspected poisoning guidance',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: GuideScreen()));

    expect(find.textContaining('Suspected poisoning?'), findsOneWidget);
    expect(find.text('Veterinary advice disclaimer'), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Protein (Crude vs. Dry-Matter)'), findsOneWidget);
    expect(find.text('Moisture'), findsOneWidget);
    expect(find.text('Nutritional Adequacy'), findsOneWidget);
    expect(find.text('Life Stages'), findsOneWidget);
  });
}
