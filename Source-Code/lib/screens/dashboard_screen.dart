import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/metric_tile.dart';
import '../widgets/safety_badge.dart';
import 'guide_screen.dart';
import 'history_screen.dart';
import 'pet_form_screen.dart';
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
    final criticalScans =
        appState.scans.where((s) => s.criticalCount > 0 || s.warningCount > 0).toList();
    final savedProducts = appState.scans.where((s) => s.isFavorite).toList();
    final recentScans = appState.scans.take(4).toList();
    final isWide = MediaQuery.of(context).size.width >= 680;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              // Header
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
              const SizedBox(height: 18),

              // 1. Scan Food Hero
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
                          label: const Text('Scan food'),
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

              // Quick stats grid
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
                    label: 'Recent scans',
                    value: '$totalScans',
                    icon: Icons.history_outlined,
                  ),
                  MetricTile(
                    label: 'Saved products',
                    value: '${savedProducts.length}',
                    icon: Icons.favorite_outline,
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
                ],
              ),
              const SizedBox(height: 20),

              // 2. Quick Access: Comparison & History
              Row(
                children: [
                  Expanded(
                    child: _QuickAccessCard(
                      icon: Icons.compare_arrows_outlined,
                      title: 'Comparison',
                      subtitle: '${appState.compareIds.length}/3 selected',
                      onTap: onCompareTap,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAccessCard(
                      icon: Icons.history_outlined,
                      title: 'History',
                      subtitle: '$totalScans saved scan(s)',
                      onTap: () => AppRoutes.push(
                        context,
                        HistoryScreen(appState: appState),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // 3. Pet Profiles strip
              _SectionHeader(
                title: 'Pet profiles',
                actionLabel: 'Manage',
                onAction: onPetsTap,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ...appState.pets.map(
                      (pet) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _PetMiniCard(
                          pet: pet,
                          onTap: () => appState.setActivePet(pet.id),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 132,
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => AppRoutes.push(
                            context,
                            PetFormScreen(appState: appState),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  color: colors.primary,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Add pet',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 4. Warnings Summary
              _SectionHeader(
                title: 'Warnings',
                actionLabel: 'Guide',
                onAction: () => AppRoutes.push(context, const GuideScreen()),
              ),
              const SizedBox(height: 8),
              Card(
                color: warningsFlagged > 0
                    ? colors.errorContainer.withValues(alpha: 0.35)
                    : colors.surfaceContainerLow,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Icon(
                    warningsFlagged > 0
                        ? Icons.warning_amber_rounded
                        : Icons.verified_outlined,
                    color: warningsFlagged > 0
                        ? AppTheme.avoidColor
                        : AppTheme.safeColor,
                    size: 28,
                  ),
                  title: Text(
                    warningsFlagged > 0
                        ? '$warningsFlagged warning(s) across ${criticalScans.length} scan(s)'
                        : 'No warnings flagged yet',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    warningsFlagged > 0
                        ? 'Tap to review the latest flagged product.'
                        : 'Check the offline guide for toxic ingredients & additives.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    if (criticalScans.isNotEmpty) {
                      AppRoutes.push(
                        context,
                        ScanResultScreen(
                          appState: appState,
                          record: criticalScans.first,
                        ),
                      );
                    } else {
                      AppRoutes.push(context, const GuideScreen());
                    }
                  },
                ),
              ),
              const SizedBox(height: 22),

              // 5. Saved Products (Favorites)
              _SectionHeader(
                title: 'Saved products',
                actionLabel: 'History',
                onAction: () => AppRoutes.push(
                  context,
                  HistoryScreen(appState: appState),
                ),
              ),
              const SizedBox(height: 8),
              if (savedProducts.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No favorite products yet. Tap the heart icon on any assessment result to pin it here.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...savedProducts.take(3).map(
                      (scan) => _ScanSummaryTile(
                        scan: scan,
                        appState: appState,
                        leadingIcon: Icons.favorite,
                        leadingColor: AppTheme.avoidColor,
                      ),
                    ),
              const SizedBox(height: 22),

              // 6. Recent Scans
              _SectionHeader(
                title: 'Recent scans',
                actionLabel: 'View all',
                onAction: () => AppRoutes.push(
                  context,
                  HistoryScreen(appState: appState),
                ),
              ),
              const SizedBox(height: 8),
              if (recentScans.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No scans saved yet. Tap "Scan food" to analyze ingredients, '
                      'protein, moisture, price value, and age suitability offline.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...recentScans.map(
                  (scan) => _ScanSummaryTile(
                    scan: scan,
                    appState: appState,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(icon, color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetMiniCard extends StatelessWidget {
  const _PetMiniCard({required this.pet, required this.onTap});

  final PetProfile pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent =
        pet.species == Species.cat ? AppTheme.catColor : AppTheme.dogColor;
    return SizedBox(
      width: 185,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: pet.isActive ? colors.primary : colors.outlineVariant,
            width: pet.isActive ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: accent.withValues(alpha: 0.14),
                  child: Icon(
                    pet.species == Species.cat
                        ? Icons.pets
                        : Icons.pets_outlined,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${pet.lifeStage.labelForSpecies(pet.species)} • ${pet.formattedAge}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanSummaryTile extends StatelessWidget {
  const _ScanSummaryTile({
    required this.scan,
    required this.appState,
    this.leadingIcon,
    this.leadingColor,
  });

  final ScanRecord scan;
  final AppState appState;
  final IconData? leadingIcon;
  final Color? leadingColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: leadingIcon != null
            ? Icon(leadingIcon, color: leadingColor)
            : null,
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
          '${scan.warningCount} warning(s) • '
          '${AppFormatters.shortDate(scan.scannedAt)}',
        ),
        trailing: SafetyBadge.forVerdict(
          scan.suitabilityVerdict,
          compact: true,
        ),
      ),
    );
  }
}
