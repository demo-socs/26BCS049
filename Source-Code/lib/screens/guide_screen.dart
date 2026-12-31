import 'package:material_ui/material_ui.dart';

import '../core/ingredient_rules.dart';
import '../models/ingredient_flag.dart';
import '../theme/app_theme.dart';
import '../widgets/ingredient_flag_tile.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final _searchCtrl = TextEditingController();
  IngredientCategory? _category;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = kIngredientRules.where((rule) {
      if (_category != null && rule.category != _category) return false;
      if (query.isEmpty) return true;
      return rule.name.toLowerCase().contains(query) ||
          rule.summary.toLowerCase().contains(query) ||
          rule.aliases.any((a) => a.toLowerCase().contains(query));
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pet food & safety guide'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.school_outlined), text: 'Basics & Safety'),
              Tab(icon: Icon(Icons.rule_outlined), text: 'Ingredient Rules'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: Simple explanations, disclaimer & suspected poisoning guidance
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Emergency suspected poisoning guidance
                    Card(
                      color: AppTheme.toxicColor.withValues(alpha: 0.10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: AppTheme.toxicColor.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.emergency_outlined,
                                  color: AppTheme.toxicColor,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Suspected poisoning? Act immediately',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: AppTheme.toxicColor,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              '1. Keep the food bag, wrapper, or ingredient label ready.\n'
                              '2. Note what your pet ate, roughly how much, and when.\n'
                              '3. Contact your veterinarian, an emergency animal hospital, or an animal poison control helpline immediately.\n'
                              '4. Do NOT induce vomiting or give home remedies unless a veterinarian explicitly instructs you to.',
                              style: TextStyle(height: 1.45),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Veterinary advice disclaimer
                    Card(
                      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                      child: const ListTile(
                        leading: Icon(Icons.health_and_safety_outlined),
                        title: Text(
                          'Veterinary advice disclaimer',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          'PawScan provides offline educational guidance only. It never diagnoses illness, never guarantees food safety, and does not replace advice from a licensed veterinarian.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const _GuideInfoCard(
                      icon: Icons.list_alt_outlined,
                      title: 'Ingredients',
                      body:
                          'Ingredients are generally listed by weight before cooking (heaviest first). '
                          'Named meats like "chicken" or "salmon meal" are easier to track for allergies than vague terms like "meat by-products" or "natural flavor".',
                    ),
                    const _GuideInfoCard(
                      icon: Icons.fitness_center_outlined,
                      title: 'Protein (Crude vs. Dry-Matter)',
                      body:
                          'Crude protein is the percentage printed on the label as sold. '
                          'Dry-matter protein removes water so you can fairly compare wet food and dry kibble. '
                          'Cats are obligate carnivores and generally need higher protein than dogs.',
                    ),
                    const _GuideInfoCard(
                      icon: Icons.water_drop_outlined,
                      title: 'Moisture',
                      body:
                          'Dry kibble usually has around 8–12% moisture, while wet pouches/cans often contain 75–82% moisture. '
                          'Because water dilutes percentages, PawScan only calculates dry-matter protein when confirmed protein and moisture values are present.',
                    ),
                    const _GuideInfoCard(
                      icon: Icons.fact_check_outlined,
                      title: 'Nutritional Adequacy',
                      body:
                          '"Complete and balanced" means the food is formulated to supply all essential nutrients for daily feeding. '
                          'Products labeled "for intermittent or supplemental feeding only" are treats, toppers, or supplements — not sole daily meals.',
                    ),
                    const _GuideInfoCard(
                      icon: Icons.cake_outlined,
                      title: 'Life Stages',
                      body:
                          'Puppies and kittens need extra protein and calories for growth. '
                          'Adults need balanced maintenance nutrition. '
                          'Seniors may benefit from tailored calories, joint support, or vet-guided protein levels. '
                          '"All Life Stages" formulas are designed to meet growth requirements.',
                    ),
                  ],
                ),
              ),
            ),

            // TAB 2: Searchable ingredient warning rules
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText:
                            'Search ingredient (e.g. xylitol, taurine, BHA)...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchCtrl.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _category == null,
                            onSelected: (_) =>
                                setState(() => _category = null),
                          ),
                          ...IngredientCategory.values.map(
                            (cat) => Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: FilterChip(
                                label: Text(cat.label),
                                selected: _category == cat,
                                onSelected: (v) =>
                                    setState(() => _category = v ? cat : null),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...filtered.map(
                      (rule) => IngredientFlagTile(
                        flag: IngredientFlag(
                          matchedTerm: rule.name,
                          rule: rule,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideInfoCard extends StatelessWidget {
  const _GuideInfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(icon, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
