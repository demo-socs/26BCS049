import 'package:material_ui/material_ui.dart';

import '../core/ingredient_rules.dart';
import '../models/ingredient_flag.dart';
import '../widgets/ingredient_flag_tile.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ingredient warning guide')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colors.surfaceContainerHighest,
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Offline reference of common toxic ingredients, additives, allergens, '
                'fillers, and beneficial nutrients for dogs and cats. '
                'For informational guidance only — not veterinary advice.',
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...kIngredientRules.map(
            (rule) => IngredientFlagTile(
              flag: IngredientFlag(matchedTerm: rule.name, rule: rule),
            ),
          ),
        ],
      ),
    );
  }
}
