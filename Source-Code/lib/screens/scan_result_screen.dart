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
import '../widgets/suitability_indicator.dart';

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

  PetProfile? get _evaluatedPet {
    final petId = _record.evaluatedPetId;
    if (petId == null) return null;
    return widget.appState.pets.where((p) => p.id == petId).firstOrNull;
  }

  void _reevaluateForPet(PetProfile? pet) {
    final updated = widget.appState.analyzer.reevaluateForPet(_record, pet);
    setState(() => _record = updated);
    widget.appState.updateScan(updated);
  }

  Future<void> _editOcrText() async {
    final updatedText = await showDialog<String>(
      context: context,
      builder: (_) => _EditOcrTextDialog(initialText: _record.rawLabelText),
    );

    if (updatedText == null || updatedText.isEmpty || !mounted) return;
    final reanalyzed = widget.appState.analyzer
        .analyze(
          id: _record.id,
          productName: _record.productName,
          brand: _record.brand,
          rawLabelText: updatedText,
          pet: _evaluatedPet,
          price: _record.price,
          isWetFood: _record.nutrition.isWetFood,
        )
        .copyWith(
          isFavorite: _record.isFavorite,
          scannedAt: _record.scannedAt,
        );

    setState(() => _record = reanalyzed);
    await widget.appState.updateScan(reanalyzed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OCR text updated and re-analyzed.')),
    );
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

  _AgeSuitabilitySummary _buildAgeSuitability(PetProfile? pet) {
    final labelStage = _record.targetLifeStage;
    if (pet == null) {
      return _AgeSuitabilitySummary(
        title: labelStage == LifeStage.unknown
            ? 'Life stage not specified on label'
            : 'Label targets: ${labelStage.label}',
        detail: 'Select a pet profile above to verify age suitability.',
        color: AppTheme.infoColor,
        icon: Icons.info_outline,
      );
    }
    final petStageLabel =
        '${pet.lifeStage.labelForSpecies(pet.species)} (${pet.formattedAge})';
    if (labelStage == LifeStage.allStages) {
      return _AgeSuitabilitySummary(
        title: 'Suitable for ${pet.name}’s age',
        detail: 'Formulated for All Life Stages • ${pet.name} is $petStageLabel.',
        color: AppTheme.safeColor,
        icon: Icons.check_circle_outline,
      );
    }
    if (labelStage == LifeStage.unknown) {
      return _AgeSuitabilitySummary(
        title: 'Age suitability unconfirmed',
        detail:
            'No life stage detected on label. ${pet.name} is $petStageLabel.',
        color: AppTheme.cautionColor,
        icon: Icons.help_outline,
      );
    }
    if (labelStage == pet.lifeStage) {
      return _AgeSuitabilitySummary(
        title: 'Age match for ${pet.name}',
        detail:
            'Label matches ${pet.lifeStage.labelForSpecies(pet.species)} • ${pet.name} is $petStageLabel.',
        color: AppTheme.safeColor,
        icon: Icons.check_circle_outline,
      );
    }
    return _AgeSuitabilitySummary(
      title: 'Life-stage mismatch for ${pet.name}',
      detail:
          'Label targets ${labelStage.labelForSpecies(pet.species)}, but ${pet.name} is $petStageLabel.',
      color: AppTheme.avoidColor,
      icon: Icons.warning_amber_rounded,
    );
  }

  List<String> _buildAssessmentReasons(PetProfile? pet) {
    final reasons = <String>['Base score starts at 100 before rule adjustments.'];
    for (final flag in _record.flags) {
      if (flag.isPetAllergyMatch) {
        reasons.add(
          '-25 • Matches owner-reported sensitivity (${flag.rule.name}).',
        );
      } else if (flag.rule.category == IngredientCategory.beneficial) {
        reasons.add('+3 • Contains beneficial nutrient (${flag.rule.name}).');
      } else {
        final delta = switch (flag.rule.severity) {
          WarningSeverity.critical => '-60',
          WarningSeverity.high => '-20',
          WarningSeverity.medium => '-10',
          WarningSeverity.low => '-5',
          WarningSeverity.info => '0',
        };
        if (delta != '0') {
          reasons.add(
            '$delta • ${flag.rule.severity.label}: ${flag.rule.name} '
            '(matched "${flag.matchedTerm}").',
          );
        }
      }
    }
    reasons.addAll(_record.notes);
    if (pet == null && _record.notes.isEmpty && _record.flags.isEmpty) {
      reasons.add('No flagged ingredients or species/age warnings detected.');
    }
    return reasons;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final currency = _record.price?.currency ?? widget.appState.currencySymbol;
    final inCompare = widget.appState.isInCompare(_record.id);
    final pet = _evaluatedPet;
    final ageSummary = _buildAgeSuitability(pet);
    final assessmentReasons = _buildAssessmentReasons(pet);

    final knownHazards = _record.flags
        .where((f) =>
            !f.isPetAllergyMatch &&
            f.rule.category == IngredientCategory.toxic)
        .toList();
    final sensitivities = _record.flags
        .where((f) =>
            f.isPetAllergyMatch ||
            f.rule.category == IngredientCategory.allergen)
        .toList();
    final uncertain = _record.flags
        .where((f) =>
            !f.isPetAllergyMatch &&
            f.rule.category == IngredientCategory.uncertain)
        .toList();
    final additivesAndFillers = _record.flags
        .where((f) =>
            !f.isPetAllergyMatch &&
            (f.rule.category == IngredientCategory.additive ||
                f.rule.category == IngredientCategory.filler))
        .toList();
    final beneficial = _record.flags
        .where((f) => f.rule.category == IngredientCategory.beneficial)
        .toList();
    final pricePerKg = _record.price?.pricePerKg;
    final pricePer100gProtein =
        _record.price?.pricePer100gProtein(_record.nutrition.crudeProteinPct);
    final isWide = MediaQuery.of(context).size.width >= 640;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment result'),
        actions: [
          IconButton(
            tooltip: 'Edit OCR text',
            onPressed: _editOcrText,
            icon: const Icon(Icons.edit_note_outlined),
          ),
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
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // 1. Product Name, Score & Verdict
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
                            avatar: const Icon(Icons.category_outlined, size: 16),
                            label: Text(_record.productType.label),
                          ),
                          Chip(
                            avatar: const Icon(Icons.fact_check_outlined, size: 16),
                            label: Text(_record.adequacy.label),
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
                              (p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${p.name} (${p.species.label}, '
                                  '${p.lifeStage.labelForSpecies(p.species)})',
                                ),
                              ),
                            ),
                          ],
                          onChanged: (petId) {
                            final selected = widget.appState.pets
                                .where((p) => p.id == petId)
                                .firstOrNull;
                            _reevaluateForPet(selected);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 1.5 Explainable Suitability Indicator
              SuitabilityIndicator(record: _record, pet: pet),
              const SizedBox(height: 14),

              // 2. Age Suitability
              Text(
                'Age suitability',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Card(
                color: ageSummary.color.withValues(alpha: 0.10),
                child: ListTile(
                  leading: Icon(ageSummary.icon, color: ageSummary.color, size: 28),
                  title: Text(
                    ageSummary.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: ageSummary.color,
                    ),
                  ),
                  subtitle: Text(
                    _record.adequacyStatement != null
                        ? '${ageSummary.detail}\nAdequacy: "${_record.adequacyStatement}"'
                        : ageSummary.detail,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Protein, Moisture & Price
              Text(
                'Protein, moisture & price',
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
                  crossAxisCount: isWide ? 3 : 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 136,
                ),
                children: [
                  MetricTile(
                    label: 'Crude protein',
                    value: _record.nutrition.hasConfirmedProtein
                        ? AppFormatters.percent(
                            _record.nutrition.crudeProteinPct,
                          )
                        : 'Missing',
                    icon: Icons.fitness_center_outlined,
                    subtitle: _record.nutrition.hasConfirmedProtein
                        ? 'Confirmed'
                        : 'Not on label',
                  ),
                  MetricTile(
                    label: 'Dry-matter protein',
                    value: _record.nutrition.dryMatterProteinPct != null
                        ? AppFormatters.percent(
                            _record.nutrition.dryMatterProteinPct,
                          )
                        : 'N/A',
                    icon: Icons.science_outlined,
                    subtitle: _record.nutrition.dryMatterProteinPct != null
                        ? 'Calculated'
                        : 'Needs protein & moisture',
                  ),
                  MetricTile(
                    label: 'Moisture',
                    value: _record.nutrition.hasConfirmedMoisture
                        ? AppFormatters.percent(_record.nutrition.moisturePct)
                        : 'Missing',
                    icon: Icons.water_drop_outlined,
                    subtitle: _record.nutrition.hasConfirmedMoisture
                        ? 'Confirmed'
                        : 'Not on label',
                  ),
                  MetricTile(
                    label: 'Pack price',
                    value: _record.price != null
                        ? AppFormatters.currency(
                            _record.price?.price,
                            symbol: currency,
                          )
                        : 'Missing',
                    icon: Icons.sell_outlined,
                    subtitle: _record.price != null
                        ? 'Confirmed • ${AppFormatters.weightKg(_record.price!.weightKg)}'
                        : 'Not entered',
                  ),
                  MetricTile(
                    label: 'Price per kg',
                    value: pricePerKg != null
                        ? AppFormatters.currency(pricePerKg, symbol: currency)
                        : 'Unavailable',
                    icon: Icons.payments_outlined,
                    subtitle: pricePerKg != null ? 'Calculated' : 'Missing price/wt',
                  ),
                  MetricTile(
                    label: 'Per 100g protein',
                    value: pricePer100gProtein != null
                        ? AppFormatters.currency(
                            pricePer100gProtein,
                            symbol: currency,
                          )
                        : 'Unavailable',
                    icon: Icons.savings_outlined,
                    subtitle: pricePer100gProtein != null
                        ? 'Calculated'
                        : 'Needs protein & price',
                  ),
                ],
              ),
              if (_record.nutrition.missingNutritionFields.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Missing nutrition info: ${_record.nutrition.missingNutritionFields.join(', ')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.cautionColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
              const SizedBox(height: 16),

              // 4. Separate Warning Groups (Hazards, Sensitivities, Uncertain, Additives)
              Text(
                'Known hazards (${knownHazards.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (knownHazards.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text('No known toxic hazards detected for this pet.'),
                  ),
                )
              else
                ...knownHazards.map((f) => IngredientFlagTile(flag: f)),

              if (sensitivities.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Sensitivities & allergens (${sensitivities.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...sensitivities.map((f) => IngredientFlagTile(flag: f)),
              ],

              if (uncertain.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Uncertain ingredients (${uncertain.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...uncertain.map((f) => IngredientFlagTile(flag: f)),
              ],

              if (additivesAndFillers.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Additives & fillers (${additivesAndFillers.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...additivesAndFillers.map((f) => IngredientFlagTile(flag: f)),
              ],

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
              const SizedBox(height: 16),

              // 5. Transparent Assessment Reasons
              Text(
                'Why this rating? (Assessment breakdown)',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...assessmentReasons.map(
                        (reason) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.subdirectory_arrow_right, size: 16),
                              const SizedBox(width: 6),
                              Expanded(child: Text(reason)),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 20),
                      Text(
                        'Final score: ${_record.suitabilityScore}/100 → ${_record.suitabilityVerdict.label}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 6. Extracted Ingredients
              Text(
                'Extracted ingredients (${_record.parsedIngredients.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: _record.parsedIngredients.isEmpty
                      ? const Text('No individual ingredients extracted yet.')
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _record.parsedIngredients
                              .map((item) => Chip(label: Text(item)))
                              .toList(),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // 7. Raw OCR Text with Edit button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Raw OCR / label text',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  TextButton.icon(
                    onPressed: _editOcrText,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit text'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Card(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _record.rawLabelText.isEmpty
                        ? 'No raw label text saved.'
                        : _record.rawLabelText,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ),
              ),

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

class _EditOcrTextDialog extends StatefulWidget {
  const _EditOcrTextDialog({required this.initialText});

  final String initialText;

  @override
  State<_EditOcrTextDialog> createState() => _EditOcrTextDialogState();
}

class _EditOcrTextDialogState extends State<_EditOcrTextDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit OCR / label text'),
      content: SizedBox(
        width: 520,
        child: TextField(
          controller: _controller,
          minLines: 5,
          maxLines: 12,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Raw extracted text',
            hintText: 'Correct any OCR typos in ingredients or % values...',
            alignLabelWithHint: true,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          icon: const Icon(Icons.refresh),
          label: const Text('Re-analyze'),
        ),
      ],
    );
  }
}

class _AgeSuitabilitySummary {
  const _AgeSuitabilitySummary({
    required this.title,
    required this.detail,
    required this.color,
    required this.icon,
  });

  final String title;
  final String detail;
  final Color color;
  final IconData icon;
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
