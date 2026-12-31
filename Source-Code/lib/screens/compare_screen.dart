import 'package:material_ui/material_ui.dart';

import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/safety_badge.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({
    super.key,
    required this.appState,
    this.onScanTap,
  });

  final AppState appState;
  final VoidCallback? onScanTap;

  @override
  Widget build(BuildContext context) {
    final selected = appState.compareScans;
    final allScans = appState.scans;
    final activePet = appState.activePet;
    final colors = Theme.of(context).colorScheme;

    final differences = selected.length >= 2
        ? _buildDifferencesExplanation(selected, activePet)
        : const <String>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare protein & price'),
        actions: [
          if (selected.isNotEmpty)
            TextButton(
              onPressed: appState.clearCompare,
              child: const Text('Clear'),
            ),
        ],
      ),
      body: allScans.isEmpty
          ? EmptyState(
              icon: Icons.compare_arrows_outlined,
              title: 'No products to compare yet',
              message:
                  'Scan at least 2 dog or cat foods to compare protein, price per kg, ingredient warnings, and pet age suitability side by side.',
              actionLabel: onScanTap != null ? 'Scan a product' : null,
              onAction: onScanTap,
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: [
                    Text(
                      'Select up to 3 saved products',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: allScans.map((scan) {
                        final isSelected = appState.isInCompare(scan.id);
                        return FilterChip(
                          label: Text(scan.productName),
                          selected: isSelected,
                          onSelected: (_) async {
                            final ok = await appState.toggleCompare(scan.id);
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Maximum 3 products can be compared at once.',
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    if (selected.length < 2)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(18),
                          child: Text(
                            'Pick at least 2 products above to view the side-by-side comparison and trade-off explanation.',
                          ),
                        ),
                      )
                    else ...[
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: [
                              const DataColumn(label: Text('Metric')),
                              ...selected.map(
                                (s) => DataColumn(
                                  label: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 165),
                                    child: Text(
                                      s.productName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            rows: [
                              _verdictRow(selected),
                              _textRow(
                                'Pet age suitability',
                                selected
                                    .map((s) => _ageSuitabilityLabel(s, activePet))
                                    .toList(),
                              ),
                              _textRow(
                                'Suitability score',
                                selected
                                    .map((s) => '${s.suitabilityScore}/100')
                                    .toList(),
                              ),
                              _textRow(
                                'Dry-matter protein (calc.)',
                                selected
                                    .map(
                                      (s) => s.nutrition.dryMatterProteinPct !=
                                              null
                                          ? AppFormatters.percent(
                                              s.nutrition.dryMatterProteinPct,
                                            )
                                          : 'Unavailable',
                                    )
                                    .toList(),
                              ),
                              _textRow(
                                'Crude protein (confirmed)',
                                selected
                                    .map(
                                      (s) => s.nutrition.hasConfirmedProtein
                                          ? AppFormatters.percent(
                                              s.nutrition.crudeProteinPct,
                                            )
                                          : 'Missing',
                                    )
                                    .toList(),
                              ),
                              _textRow(
                                'Moisture (confirmed)',
                                selected
                                    .map(
                                      (s) => s.nutrition.hasConfirmedMoisture
                                          ? AppFormatters.percent(
                                              s.nutrition.moisturePct,
                                            )
                                          : 'Missing',
                                    )
                                    .toList(),
                              ),
                              _textRow(
                                'Price / kg (calc.)',
                                selected.map((s) {
                                  final perKg = s.price?.pricePerKg;
                                  final cur =
                                      s.price?.currency ?? appState.currencySymbol;
                                  return perKg != null
                                      ? AppFormatters.currency(
                                          perKg,
                                          symbol: cur,
                                        )
                                      : 'Unavailable';
                                }).toList(),
                              ),
                              _textRow(
                                'Price / 100g protein (calc.)',
                                selected.map((s) {
                                  final p100 = s.price?.pricePer100gProtein(
                                    s.nutrition.crudeProteinPct,
                                  );
                                  final cur =
                                      s.price?.currency ?? appState.currencySymbol;
                                  return p100 != null
                                      ? AppFormatters.currency(
                                          p100,
                                          symbol: cur,
                                        )
                                      : 'Unavailable';
                                }).toList(),
                              ),
                              _textRow(
                                'Ingredient warnings',
                                selected
                                    .map(
                                      (s) => s.criticalCount > 0
                                          ? '${s.warningCount} (${s.criticalCount} hazard)'
                                          : '${s.warningCount}',
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Neutral trade-off explanation (no universal "best" label)
                      Card(
                        color: colors.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.balance_outlined,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Key differences & trade-offs',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ...differences.map(
                                (line) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.subdirectory_arrow_right,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text(line)),
                                    ],
                                  ),
                                ),
                              ),
                              const Divider(height: 20),
                              Text(
                                'There is no universal best food — the right choice depends on your pet’s species, age, sensitivities, health needs, and budget. Confirm with your veterinarian if unsure.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  String _ageSuitabilityLabel(ScanRecord scan, PetProfile? pet) {
    final stage = scan.targetLifeStage;
    if (stage == LifeStage.unknown) return 'Not stated';
    if (pet == null) return stage.label;
    if (stage == LifeStage.allStages) return 'All stages (matches)';
    if (stage == pet.lifeStage) {
      return 'Matches ${pet.lifeStage.labelForSpecies(pet.species)}';
    }
    return 'Targets ${stage.labelForSpecies(pet.species)} (mismatch)';
  }

  List<String> _buildDifferencesExplanation(
    List<ScanRecord> selected,
    PetProfile? activePet,
  ) {
    final notes = <String>[];

    // Protein comparison
    final withProtein = selected
        .where((s) => s.nutrition.dryMatterProteinPct != null)
        .toList();
    if (withProtein.length >= 2) {
      withProtein.sort((a, b) => b.nutrition.dryMatterProteinPct!
          .compareTo(a.nutrition.dryMatterProteinPct!));
      final high = withProtein.first;
      final low = withProtein.last;
      final diff = high.nutrition.dryMatterProteinPct! -
          low.nutrition.dryMatterProteinPct!;
      if (diff >= 0.5) {
        notes.add(
          'Protein: ${high.productName} has ${diff.toStringAsFixed(1)} percentage points more calculated dry-matter protein than ${low.productName}.',
        );
      } else {
        notes.add(
          'Protein: Calculated dry-matter protein levels are very similar across these products.',
        );
      }
    } else {
      notes.add(
        'Protein: Confirmed protein and moisture are missing on one or more products, so dry-matter protein cannot be fully compared.',
      );
    }

    // Price per kg comparison (only when same currency)
    final withPrice =
        selected.where((s) => s.price?.pricePerKg != null).toList();
    if (withPrice.length >= 2) {
      final currencies = withPrice.map((s) => s.price!.currency).toSet();
      if (currencies.length == 1) {
        withPrice
            .sort((a, b) => a.price!.pricePerKg!.compareTo(b.price!.pricePerKg!));
        final lower = withPrice.first;
        final higher = withPrice.last;
        final cur = lower.price!.currency;
        final diff = higher.price!.pricePerKg! - lower.price!.pricePerKg!;
        if (diff >= 1) {
          notes.add(
            'Price/kg: ${lower.productName} costs ${AppFormatters.currency(diff, symbol: cur)}/kg less than ${higher.productName}.',
          );
        } else {
          notes.add('Price/kg: Costs per kilogram are roughly equal.');
        }
      } else {
        notes.add(
          'Price/kg: Products use different currencies (${currencies.join(', ')}), so prices are shown separately without automatic conversion.',
        );
      }
    } else {
      notes.add(
        'Price/kg: Pack price or weight is unavailable for one or more products.',
      );
    }

    // Warnings comparison
    final byWarnings = [...selected]
      ..sort((a, b) => a.warningCount.compareTo(b.warningCount));
    if (byWarnings.first.warningCount != byWarnings.last.warningCount) {
      notes.add(
        'Ingredient warnings: ${byWarnings.first.productName} has fewer flagged items (${byWarnings.first.warningCount}) than ${byWarnings.last.productName} (${byWarnings.last.warningCount}).',
      );
    } else {
      notes.add(
        'Ingredient warnings: All selected products have ${byWarnings.first.warningCount} flagged item(s).',
      );
    }

    // Pet age suitability note
    if (activePet != null) {
      final matches = selected
          .where((s) =>
              s.targetLifeStage == LifeStage.allStages ||
              s.targetLifeStage == activePet.lifeStage)
          .map((s) => s.productName)
          .toList();
      final mismatches = selected
          .where((s) =>
              s.targetLifeStage != LifeStage.unknown &&
              s.targetLifeStage != LifeStage.allStages &&
              s.targetLifeStage != activePet.lifeStage)
          .map((s) => s.productName)
          .toList();
      if (matches.isNotEmpty || mismatches.isNotEmpty) {
        notes.add(
          'Age suitability (${activePet.name}, ${activePet.lifeStage.labelForSpecies(activePet.species)}): '
          '${matches.isNotEmpty ? 'Matches ${matches.join(', ')}. ' : ''}'
          '${mismatches.isNotEmpty ? 'Mismatches ${mismatches.join(', ')}.' : ''}'
              .trim(),
        );
      }
    } else {
      notes.add(
        'Age suitability: Add or select an active pet profile to compare age matches.',
      );
    }

    return notes;
  }

  DataRow _verdictRow(List<ScanRecord> selected) {
    return DataRow(
      cells: [
        const DataCell(Text('Assessment')),
        ...selected.map(
          (s) => DataCell(
            SafetyBadge.forVerdict(s.suitabilityVerdict, compact: true),
          ),
        ),
      ],
    );
  }

  DataRow _textRow(String label, List<String> values) {
    return DataRow(
      cells: [
        DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        ...values.map(
          (v) => DataCell(
            Text(
              v,
              style: TextStyle(
                color: v == 'Unavailable' || v == 'Missing'
                    ? AppTheme.cautionColor
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
