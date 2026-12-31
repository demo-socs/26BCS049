import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/app_state.dart';
import 'screens/compare_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/pets_screen.dart';
import 'screens/scan_screen.dart';
import 'theme/app_theme.dart';

class PawScanApp extends StatefulWidget {
  const PawScanApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<PawScanApp> createState() => _PawScanAppState();
}

class _PawScanAppState extends State<PawScanApp> {
  late final AppState _appState = widget.appState ?? AppState();
  int _selectedIndex = 0;

  @override
  void dispose() {
    if (widget.appState == null) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        final destinations = <Widget>[
          DashboardScreen(
            appState: _appState,
            onScanTap: () => setState(() => _selectedIndex = 1),
            onPetsTap: () => setState(() => _selectedIndex = 3),
          ),
          ScanScreen(appState: _appState),
          CompareScreen(appState: _appState),
          PetsScreen(appState: _appState),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appState.themeMode,
          home: Scaffold(
            body: IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.document_scanner_outlined),
                  selectedIcon: Icon(Icons.document_scanner),
                  label: 'Scan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.compare_arrows_outlined),
                  selectedIcon: Icon(Icons.compare_arrows),
                  label: 'Compare',
                ),
                NavigationDestination(
                  icon: Icon(Icons.pets_outlined),
                  selectedIcon: Icon(Icons.pets),
                  label: 'Pets',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
