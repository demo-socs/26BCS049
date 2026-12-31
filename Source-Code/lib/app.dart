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
            onCompareTap: () => setState(() => _selectedIndex = 2),
            onPetsTap: () => setState(() => _selectedIndex = 3),
          ),
          ScanScreen(appState: _appState),
          CompareScreen(
            appState: _appState,
            onScanTap: () => setState(() => _selectedIndex = 1),
          ),
          PetsScreen(appState: _appState),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appState.themeMode,
          home: Builder(
            builder: (appContext) => LayoutBuilder(
              builder: (context, constraints) {
                final useRail = constraints.maxWidth >= 720;
                final body = IndexedStack(
                  index: _selectedIndex,
                  children: destinations,
                );

                if (useRail) {
                  return Scaffold(
                    body: Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: (i) =>
                              setState(() => _selectedIndex = i),
                          labelType: NavigationRailLabelType.all,
                          leading: Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 16),
                            child: Icon(
                              Icons.pets,
                              size: 32,
                              color: Theme.of(appContext).colorScheme.primary,
                            ),
                          ),
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home),
                            label: Text('Home'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.document_scanner_outlined),
                            selectedIcon: Icon(Icons.document_scanner),
                            label: Text('Scan'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.compare_arrows_outlined),
                            selectedIcon: Icon(Icons.compare_arrows),
                            label: Text('Compare'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.pets_outlined),
                            selectedIcon: Icon(Icons.pets),
                            label: Text('Pets'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: body),
                    ],
                  ),
                );
              }

              return Scaffold(
                body: body,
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
              );
              },
            ),
          ),
        );
      },
    );
  }
}
