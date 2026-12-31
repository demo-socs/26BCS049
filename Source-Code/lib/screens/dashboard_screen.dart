import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../widgets/metric_tile.dart';
import '../widgets/pet_avatar_chip.dart';
import '../widgets/safety_badge.dart';
import 'guide_screen.dart';
import 'history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.appState,
    required this.onScanTap,
    required this.onPetsTap,
  });

  final AppState appState;
  final VoidCallback onScanTap;
  final VoidCallback onPetsTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final totalScans = appState.scans.length;
    final warningsFlagged =
        appState.scans.fold<int>(0, (sum, s) => sum + s.warningCount);
    final recentScans = appState.scans.take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppConstants.appTagline,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ingredient warning guide',
                onPressed: () => AppRoutes.push(context, const GuideScreen()),
                icon: const Icon(Icons.menu_book_outlined),
              ),
              IconButton(
                tooltip: 'Switch theme (${appState.themeMode.name})',
                onPressed: appState.cycleThemeMode,
                icon: Icon(switch (appState.themeMode) {
                  ThemeMode.light => Icons.light_mode_outlined,
                  ThemeMode.dark => Icons.dark_mode_outlined,
                  ThemeMode.system => Icons.brightness_auto_outlined,
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: PetAvatarChip(pet: appState.activePet, onTap: onPetsTap),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.tertiary],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OFFLINE LABEL CHECKER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Scan pet food for hidden risks & protein value',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onScanTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.primary,
                  ),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scan food label'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Scans saved',
                  value: '$totalScans',
                  icon: Icons.history_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricTile(
                  label: 'Warnings flagged',
                  value: '$warningsFlagged',
                  icon: Icons.warning_amber_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent scans',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () =>
                    AppRoutes.push(context, HistoryScreen(appState: appState)),
                child: const Text('View all'),
              ),
            ],
          ),
          if (recentScans.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No scans yet. Tap "Scan food label" to analyze ingredients, '
                  'check age suitability, and save results offline.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            )
          else
            ...recentScans.map(
              (scan) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    scan.productName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Score ${scan.suitabilityScore}/100 • ${scan.warningCount} warnings',
                  ),
                  trailing: SafetyBadge.forVerdict(
                    scan.suitabilityVerdict,
                    compact: true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
