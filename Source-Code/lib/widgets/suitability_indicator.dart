import 'package:material_ui/material_ui.dart';

import '../models/ingredient_flag.dart';
import '../models/pet_profile.dart';
import '../models/scan_record.dart';
import '../theme/app_theme.dart';

enum _CheckStatus { pass, warn, fail, unknown }

class _CheckItem {
  const _CheckItem({
    required this.title,
    required this.detail,
    required this.status,
  });

  final String title;
  final String detail;
  final _CheckStatus status;
}

/// Explainable food suitability indicator combining ingredient concerns,
/// species match, life-stage match, and nutritional adequacy checks.
/// Clearly states "Suitable", "Caution", or "Insufficient Data" with reasons
/// and explicitly reminds users that it never guarantees food safety.
class SuitabilityIndicator extends StatelessWidget {
  const SuitabilityIndicator({
    super.key,
    required this.record,
    required this.pet,
  });

  final ScanRecord record;
  final PetProfile? pet;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = _headlineFor(record.suitabilityVerdict);
    final checks = _buildChecks();

    return Card(
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.16),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Suitability Indicator',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        label,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(color: color, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                if (record.suitabilityVerdict != SuitabilityVerdict.unknown)
                  Text(
                    '${record.suitabilityScore}/100',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            ...checks.map((item) => _CheckRow(item: item)),
            const Divider(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'This indicator never guarantees food safety. It is an offline heuristic guide — always verify the physical label and consult your veterinarian.',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  (String, Color, IconData) _headlineFor(SuitabilityVerdict verdict) {
    return switch (verdict) {
      SuitabilityVerdict.suitable => (
          'Suitable',
          AppTheme.safeColor,
          Icons.check_circle_outline,
        ),
      SuitabilityVerdict.caution => (
          'Caution',
          AppTheme.cautionColor,
          Icons.warning_amber_rounded,
        ),
      SuitabilityVerdict.notRecommended => (
          'Caution (Not Recommended)',
          AppTheme.avoidColor,
          Icons.error_outline,
        ),
      SuitabilityVerdict.unsafe => (
          'Caution (Known Hazard)',
          AppTheme.toxicColor,
          Icons.dangerous_outlined,
        ),
      SuitabilityVerdict.unknown => (
          'Insufficient Data',
          AppTheme.infoColor,
          Icons.help_outline,
        ),
    };
  }

  List<_CheckItem> _buildChecks() {
    // 1. Ingredient concerns
    final hasToxic = record.flags
        .any((f) => f.rule.category == IngredientCategory.toxic);
    final hasAllergy = record.flags.any((f) => f.isPetAllergyMatch);
    final hasAdditiveOrUncertain = record.flags.any((f) =>
        f.rule.category == IngredientCategory.additive ||
        f.rule.category == IngredientCategory.uncertain);

    final _CheckItem ingredientCheck;
    if (record.parsedIngredients.isEmpty) {
      ingredientCheck = const _CheckItem(
        title: 'Ingredient concerns',
        detail: 'No ingredients extracted yet — scan or paste label text.',
        status: _CheckStatus.unknown,
      );
    } else if (hasToxic) {
      ingredientCheck = _CheckItem(
        title: 'Ingredient concerns',
        detail: '${record.criticalCount} known hazard(s) flagged.',
        status: _CheckStatus.fail,
      );
    } else if (hasAllergy) {
      ingredientCheck = const _CheckItem(
        title: 'Ingredient concerns',
        detail: 'Matches an owner-reported sensitivity for this pet.',
        status: _CheckStatus.fail,
      );
    } else if (hasAdditiveOrUncertain) {
      ingredientCheck = _CheckItem(
        title: 'Ingredient concerns',
        detail:
            '${record.warningCount} additive, filler, or uncertain term(s) noted.',
        status: _CheckStatus.warn,
      );
    } else {
      ingredientCheck = const _CheckItem(
        title: 'Ingredient concerns',
        detail: 'No listed hazards or matching sensitivities found.',
        status: _CheckStatus.pass,
      );
    }

    // 2. Species check
    final currentPet = pet;
    final _CheckItem speciesCheck;
    if (record.targetSpecies == null || currentPet == null) {
      speciesCheck = _CheckItem(
        title: 'Species check',
        detail: record.targetSpecies == null
            ? 'Target species not stated on label.'
            : 'Label targets ${record.targetSpecies!.label}s; select a pet profile to match.',
        status: _CheckStatus.unknown,
      );
    } else if (record.targetSpecies == currentPet.species) {
      speciesCheck = _CheckItem(
        title: 'Species check',
        detail: 'Matches ${currentPet.name} (${currentPet.species.label}).',
        status: _CheckStatus.pass,
      );
    } else {
      speciesCheck = _CheckItem(
        title: 'Species check',
        detail:
            'Label is for ${record.targetSpecies!.label}s, but ${currentPet.name} is a ${currentPet.species.label}.',
        status: _CheckStatus.fail,
      );
    }

    // 3. Life-stage check
    final _CheckItem stageCheck;
    if (record.targetLifeStage == LifeStage.unknown || currentPet == null) {
      stageCheck = _CheckItem(
        title: 'Life-stage check',
        detail: record.targetLifeStage == LifeStage.unknown
            ? 'Life stage not stated on label.'
            : 'Label targets ${record.targetLifeStage.label}; select a pet to match.',
        status: _CheckStatus.unknown,
      );
    } else if (record.targetLifeStage == LifeStage.allStages ||
        record.targetLifeStage == currentPet.lifeStage) {
      stageCheck = _CheckItem(
        title: 'Life-stage check',
        detail:
            'Matches ${currentPet.name} (${currentPet.lifeStage.labelForSpecies(currentPet.species)}).',
        status: _CheckStatus.pass,
      );
    } else {
      stageCheck = _CheckItem(
        title: 'Life-stage check',
        detail:
            'Label targets ${record.targetLifeStage.labelForSpecies(currentPet.species)}, '
            'not ${currentPet.lifeStage.labelForSpecies(currentPet.species)}.',
        status: _CheckStatus.warn,
      );
    }

    // 4. Nutritional adequacy check
    final _CheckItem adequacyCheck = switch (record.adequacy) {
      NutritionalAdequacy.completeAndBalanced => const _CheckItem(
          title: 'Nutritional adequacy',
          detail: 'Complete & balanced statement detected.',
          status: _CheckStatus.pass,
        ),
      NutritionalAdequacy.intermittentOnly => const _CheckItem(
          title: 'Nutritional adequacy',
          detail: 'Intermittent or supplemental feeding only (not a sole diet).',
          status: _CheckStatus.warn,
        ),
      NutritionalAdequacy.unknown => const _CheckItem(
          title: 'Nutritional adequacy',
          detail: 'No nutritional adequacy statement found on label.',
          status: _CheckStatus.unknown,
        ),
    };

    return [ingredientCheck, speciesCheck, stageCheck, adequacyCheck];
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.item});

  final _CheckItem item;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (item.status) {
      _CheckStatus.pass => (Icons.check_circle_outline, AppTheme.safeColor),
      _CheckStatus.warn => (Icons.warning_amber_rounded, AppTheme.cautionColor),
      _CheckStatus.fail => (Icons.cancel_outlined, AppTheme.toxicColor),
      _CheckStatus.unknown => (Icons.help_outline, AppTheme.infoColor),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.bodySmall,
                children: [
                  TextSpan(
                    text: '${item.title}: ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: item.detail),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
