import 'package:material_ui/material_ui.dart';

import '../core/ingredient_rules.dart';
import '../models/ingredient_flag.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Ingredient warning guide')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'Offline reference of common toxic ingredients, additives, allergens, '
                    'fillers, and beneficial nutrients for dogs and cats. '
                    'For informational guidance only — not veterinary advice.',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search ingredient (e.g. xylitol, taurine, BHA)...',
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
                      onSelected: (_) => setState(() => _category = null),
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
                  flag: IngredientFlag(matchedTerm: rule.name, rule: rule),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
