import 'package:material_ui/material_ui.dart';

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
    final currency = appState.currencySymbol;

    double? bestDmProtein;
    double? lowestPricePerKg;
    double? lowestPricePer100gProtein;

    for (final s in selected) {
      final dm = s.nutrition.dryMatterProteinPct;
      if (dm != null && (bestDmProtein == null || dm > bestDmProtein)) {
        bestDmProtein = dm;
      }
      final pkg = s.price?.pricePerKg;
      if (pkg != null && (lowestPricePerKg == null || pkg < lowestPricePerKg)) {
        lowestPricePerKg = pkg;
      }
      final p100 = s.price?.pricePer100gProtein(s.nutrition.crudeProteinPct);
      if (p100 != null &&
          (lowestPricePer100gProtein == null ||
              p100 < lowestPricePer100gProtein)) {
        lowestPricePer100gProtein = p100;
      }
    }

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
                  'Scan at least 2 dog or cat foods to compare dry-matter protein %, price per kg, and cost per 100g of protein.',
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
                            'Pick at least 2 products above to view the side-by-side comparison matrix.',
                          ),
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            const DataColumn(label: Text('Metric')),
                            ...selected.map(
                              (s) => DataColumn(
                                label: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 160),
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
                              'Suitability score',
                              selected.map((s) => '${s.suitabilityScore}/100').toList(),
                            ),
                            _highlightRow(
                              'Dry-matter protein (calc.)',
                              selected.map((s) => s.nutrition.dryMatterProteinPct).toList(),
                              bestDmProtein,
                              (v) => v == null ? 'Missing' : AppFormatters.percent(v),
                            ),
                            _textRow(
                              'Crude protein (confirmed)',
                              selected
                                  .map(
                                    (s) => s.nutrition.hasConfirmedProtein
                                        ? AppFormatters.percent(s.nutrition.crudeProteinPct)
                                        : 'Missing',
                                  )
                                  .toList(),
                            ),
                            _textRow(
                              'Moisture (confirmed)',
                              selected
                                  .map(
                                    (s) => s.nutrition.hasConfirmedMoisture
                                        ? AppFormatters.percent(s.nutrition.moisturePct)
                                        : 'Missing',
                                  )
                                  .toList(),
                            ),
                            _highlightRow(
                              'Price / kg',
                              selected.map((s) => s.price?.pricePerKg).toList(),
                              lowestPricePerKg,
                              (v) => AppFormatters.currency(v, symbol: currency),
                            ),
                            _highlightRow(
                              'Price / 100g protein',
                              selected
                                  .map(
                                    (s) => s.price?.pricePer100gProtein(
                                      s.nutrition.crudeProteinPct,
                                    ),
                                  )
                                  .toList(),
                              lowestPricePer100gProtein,
                              (v) => AppFormatters.currency(v, symbol: currency),
                            ),
                            _textRow(
                              'Warnings',
                              selected.map((s) => '${s.warningCount}').toList(),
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

  DataRow _verdictRow(List<ScanRecord> selected) {
    return DataRow(
      cells: [
        const DataCell(Text('Safety rating')),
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
        ...values.map((v) => DataCell(Text(v))),
      ],
    );
  }

  DataRow _highlightRow(
    String label,
    List<double?> values,
    double? bestValue,
    String Function(double?) format,
  ) {
    return DataRow(
      cells: [
        DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        ...values.map((v) {
          final isBest = v != null && bestValue != null && (v - bestValue).abs() < 0.01;
          return DataCell(
            Text(
              isBest ? '${format(v)} ★' : format(v),
              style: TextStyle(
                color: isBest ? AppTheme.safeColor : null,
                fontWeight: isBest ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          );
        }),
      ],
    );
  }
}
