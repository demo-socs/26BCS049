import 'package:material_ui/material_ui.dart';

import '../models/ingredient_flag.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/ingredient_flag_tile.dart';
import '../widgets/metric_tile.dart';
import '../widgets/safety_badge.dart';

class ScanResultScreen extends StatefulWidget {
  const ScanResultScreen({
    super.key,
    required this.appState,
    required this.record,
  });

  final AppState appState;
  final ScanRecord record;

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  late ScanRecord _record;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
  }

  void _reevaluateForPet(PetProfile? pet) {
    final updated = widget.appState.analyzer.reevaluateForPet(_record, pet);
    setState(() => _record = updated);
    widget.appState.updateScan(updated);
  }

  Future<void> _toggleCompare() async {
    final added = await widget.appState.toggleCompare(_record.id);
    if (!mounted) return;
    if (!added) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can compare up to 3 products.')),
      );
    }
    setState(() {});
  }

  Future<void> _toggleFavorite() async {
    await widget.appState.toggleFavorite(_record.id);
    setState(() => _record = _record.copyWith(isFavorite: !_record.isFavorite));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final currency = widget.appState.currencySymbol;
    final inCompare = widget.appState.isInCompare(_record.id);
    final warnings = _record.flags
        .where((f) => f.rule.category != IngredientCategory.beneficial)
        .toList();
    final beneficial = _record.flags
        .where((f) => f.rule.category == IngredientCategory.beneficial)
        .toList();
    final pricePerKg = _record.price?.pricePerKg;
    final pricePer100gProtein =
        _record.price?.pricePer100gProtein(_record.nutrition.crudeProteinPct);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment result'),
        actions: [
          IconButton(
            tooltip: _record.isFavorite ? 'Remove favorite' : 'Favorite',
            onPressed: _toggleFavorite,
            icon: Icon(
              _record.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _record.isFavorite ? AppTheme.avoidColor : null,
            ),
          ),
          IconButton(
            tooltip: inCompare ? 'Remove from compare' : 'Add to compare',
            onPressed: _toggleCompare,
            icon: Icon(
              inCompare ? Icons.compare_arrows : Icons.compare_arrows_outlined,
              color: inCompare ? colors.primary : null,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // Score & verdict summary card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _record.productName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                if (_record.brand.isNotEmpty)
                                  Text(
                                    _record.brand,
                                    style: TextStyle(color: colors.onSurfaceVariant),
                                  ),
                              ],
                            ),
                          ),
                          SafetyBadge.forVerdict(_record.suitabilityVerdict),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            '${_record.suitabilityScore}',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: colors.primary,
                                ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '/ 100 suitability score',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: _record.suitabilityScore / 100.0,
                          minHeight: 10,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_record.targetSpecies != null)
                            Chip(
                              avatar: const Icon(Icons.pets, size: 16),
                              label: Text('For ${_record.targetSpecies!.label}s'),
                            ),
                          Chip(
                            avatar: const Icon(Icons.cake_outlined, size: 16),
                            label: Text(_record.targetLifeStage.label),
                          ),
                          Chip(
                            avatar: const Icon(Icons.warning_amber_rounded, size: 16),
                            label: Text('${_record.warningCount} warning(s)'),
                          ),
                        ],
                      ),
                      if (widget.appState.pets.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String?>(
                          initialValue: _record.evaluatedPetId,
                          decoration: const InputDecoration(
                            labelText: 'Re-check for pet profile',
                            prefixIcon: Icon(Icons.switch_account_outlined),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('General (no pet profile)'),
                            ),
                            ...widget.appState.pets.map(
                              (pet) => DropdownMenuItem(
                                value: pet.id,
                                child: Text(
                                  '${pet.name} (${pet.species.label}, '
                                  '${pet.lifeStage.labelForSpecies(pet.species)})',
                                ),
                              ),
                            ),
                          ],
                          onChanged: (petId) {
                            final pet = widget.appState.pets
                                .where((p) => p.id == petId)
                                .firstOrNull;
                            _reevaluateForPet(pet);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Notes (species mismatch, age mismatch, allergies)
              if (_record.notes.isNotEmpty) ...[
                Card(
                  color: colors.errorContainer.withValues(alpha: 0.35),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Assessment notes',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        ..._record.notes.map(
                          (note) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.priority_high, size: 16),
                                const SizedBox(width: 6),
                                Expanded(child: Text(note)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Nutrition & Price grid
              Text(
                'Protein, moisture & price value',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      MediaQuery.of(context).size.width >= 600 ? 4 : 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 126,
                ),
                children: [
                  MetricTile(
                    label: 'Crude protein',
                    value: AppFormatters.percent(
                      _record.nutrition.crudeProteinPct,
                    ),
                    icon: Icons.fitness_center_outlined,
                  ),
                  MetricTile(
                    label: 'Dry-matter protein',
                    value: AppFormatters.percent(
                      _record.nutrition.dryMatterProteinPct,
                      estimated: _record.nutrition.isMoistureEstimated,
                    ),
                    icon: Icons.science_outlined,
                    subtitle: _record.nutrition.isMoistureEstimated
                        ? 'Moisture estimated'
                        : null,
                  ),
                  MetricTile(
                    label: 'Price per kg',
                    value: AppFormatters.currency(pricePerKg, symbol: currency),
                    icon: Icons.payments_outlined,
                  ),
                  MetricTile(
                    label: 'Per 100g protein',
                    value: AppFormatters.currency(
                      pricePer100gProtein,
                      symbol: currency,
                    ),
                    icon: Icons.savings_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Warnings section
              Text(
                'Ingredient warnings (${warnings.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (warnings.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No toxic ingredients, harmful additives, or matching allergens detected.',
                    ),
                  ),
                )
              else
                ...warnings.map((f) => IngredientFlagTile(flag: f)),

              if (beneficial.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Beneficial indicators (${beneficial.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...beneficial.map((f) => IngredientFlagTile(flag: f)),
              ],

              const SizedBox(height: 14),
              Card(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Disclaimer: PawScan uses offline rule-based heuristics for educational guidance only and is not veterinary medical advice.',
                    style: TextStyle(fontSize: 12),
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

/// Extension helper so callers can push ScanResultScreen directly.
extension ScanResultNavigation on ScanResultScreen {
  static Future<void> open(
    BuildContext context,
    AppState appState,
    ScanRecord record,
  ) {
    return AppRoutes.push(
      context,
      ScanResultScreen(appState: appState, record: record),
    );
  }
}
