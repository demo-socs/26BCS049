import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('navigates across Home, Scan, Compare, Pets, History, and Guide',
      (tester) async {
    tester.view.physicalSize = const Size(500, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = await LocalStorageService.create();
    final state = AppState(storage: storage);
    await state.load();

    await tester.pumpWidget(PawScanApp(appState: state));
    await tester.pumpAndSettle();

    // Home tab renders
    expect(find.text('PawScan'), findsOneWidget);

    // Navigate to Scan tab
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan food label'), findsOneWidget);

    // Navigate to Compare tab
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('Compare protein & price'), findsOneWidget);

    // Navigate to Pets tab
    await tester.tap(find.text('Pets'));
    await tester.pumpAndSettle();
    expect(find.text('Pet profiles'), findsOneWidget);

    // Return to Home tab and open Guide
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ingredient warning guide'));
    await tester.pumpAndSettle();
    expect(find.text('Pet food & safety guide'), findsOneWidget);

    // Back to Home and open History
    await tester.pageBack();
    await tester.pumpAndSettle();
    final historyBtn = find.text('History');
    await tester.ensureVisible(historyBtn.first);
    await tester.tap(historyBtn.first);
    await tester.pumpAndSettle();
    expect(find.text('Scan history'), findsOneWidget);
  });
}
