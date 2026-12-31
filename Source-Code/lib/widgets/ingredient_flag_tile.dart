import 'package:material_ui/material_ui.dart';

import '../models/ingredient_flag.dart';
import '../theme/app_theme.dart';
import 'safety_badge.dart';

class IngredientFlagTile extends StatelessWidget {
  const IngredientFlagTile({
    super.key,
    required this.flag,
  });

  final IngredientFlag flag;

  @override
  Widget build(BuildContext context) {
    final isBeneficial = flag.rule.category == IngredientCategory.beneficial;
    final badge = isBeneficial
        ? const SafetyBadge(
            label: 'Beneficial',
            color: AppTheme.safeColor,
            icon: Icons.verified_outlined,
            compact: true,
          )
        : SafetyBadge.forSeverity(
            flag.effectiveSeverity,
            labelOverride: flag.isPetAllergyMatch ? 'Pet Allergy' : null,
            compact: true,
          );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        title: Row(
          children: [
            Expanded(
              child: Text(
                flag.rule.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            badge,
          ],
        ),
        subtitle: Text(
          'Matched: "${flag.matchedTerm}" • ${flag.rule.category.label}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(flag.rule.summary),
                const SizedBox(height: 6),
                Text(
                  'Tip: ${flag.rule.recommendation}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (flag.rule.source.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Source: ${flag.rule.source}',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
