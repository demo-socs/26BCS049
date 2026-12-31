import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../widgets/metric_tile.dart';
import '../widgets/pet_avatar_chip.dart';
import '../widgets/safety_badge.dart';
import 'guide_screen.dart';
import 'history_screen.dart';
import 'scan_result_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.appState,
    required this.onScanTap,
    required this.onCompareTap,
    required this.onPetsTap,
  });

  final AppState appState;
  final VoidCallback onScanTap;
  final VoidCallback onCompareTap;
  final VoidCallback onPetsTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final totalScans = appState.scans.length;
    final warningsFlagged =
        appState.scans.fold<int>(0, (sum, s) => sum + s.warningCount);
    final recentScans = appState.scans.take(4).toList();
    final isWide = MediaQuery.of(context).size.width >= 680;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(Icons.pets, color: colors.onPrimaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          AppConstants.appTagline,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ingredient warning guide',
                    onPressed: () =>
                        AppRoutes.push(context, const GuideScreen()),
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
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: PetAvatarChip(pet: appState.activePet, onTap: onPetsTap),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'OFFLINE • DOGS & CATS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Check pet food labels for hidden risks & real protein value',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: onScanTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colors.primary,
                          ),
                          icon: const Icon(Icons.document_scanner_outlined),
                          label: const Text('Scan food label'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              AppRoutes.push(context, const GuideScreen()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          icon: const Icon(Icons.menu_book_outlined),
                          label: const Text('Warning guide'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 118,
                ),
                children: [
                  MetricTile(
                    label: 'Scans saved',
                    value: '$totalScans',
                    icon: Icons.history_outlined,
                  ),
                  MetricTile(
                    label: 'Warnings flagged',
                    value: '$warningsFlagged',
                    icon: Icons.warning_amber_rounded,
                  ),
                  MetricTile(
                    label: 'Pet profiles',
                    value: '${appState.pets.length}',
                    icon: Icons.pets_outlined,
                  ),
                  MetricTile(
                    label: 'Compare list',
                    value: '${appState.compareIds.length}/3',
                    icon: Icons.compare_arrows_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: onPetsTap,
                    icon: const Icon(Icons.pets_outlined),
                    label: const Text('Manage pets'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onCompareTap,
                    icon: const Icon(Icons.compare_arrows_outlined),
                    label: const Text('Compare protein & price'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => AppRoutes.push(
                      context,
                      HistoryScreen(appState: appState),
                    ),
                    icon: const Icon(Icons.history_outlined),
                    label: const Text('Scan history'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent scans',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () => AppRoutes.push(
                      context,
                      HistoryScreen(appState: appState),
                    ),
                    child: const Text('View all'),
                  ),
                ],
              ),
              if (recentScans.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No scans saved yet. Tap "Scan food label" to analyze ingredients, '
                      'protein, moisture, price value, and age suitability offline.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...recentScans.map(
                  (scan) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      onTap: () => AppRoutes.push(
                        context,
                        ScanResultScreen(appState: appState, record: scan),
                      ),
                      title: Text(
                        scan.productName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Score ${scan.suitabilityScore}/100 • '
                        '${scan.warningCount} warning(s)',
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
        ),
      ),
    );
  }
}
