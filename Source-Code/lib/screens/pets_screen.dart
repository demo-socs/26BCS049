import 'package:material_ui/material_ui.dart';

import '../models/pet_profile.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import 'pet_form_screen.dart';

class PetsScreen extends StatelessWidget {
  const PetsScreen({super.key, required this.appState});

  final AppState appState;

  Future<void> _confirmDelete(BuildContext context, PetProfile pet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${pet.name}?'),
        content: const Text(
          'This removes the pet profile from local storage. Saved scans will stay in history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.toxicColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.deletePet(pet.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pets = appState.pets;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet profiles'),
        actions: [
          IconButton(
            tooltip: 'Add pet',
            onPressed: () =>
                AppRoutes.push(context, PetFormScreen(appState: appState)),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            AppRoutes.push(context, PetFormScreen(appState: appState)),
        icon: const Icon(Icons.add),
        label: const Text('Add pet'),
      ),
      body: pets.isEmpty
          ? EmptyState(
              icon: Icons.pets_outlined,
              title: 'No pet profiles yet',
              message:
                  'Add your dog or cat with age, weight, and allergies so PawScan can check food suitability automatically.',
              actionLabel: 'Add your first pet',
              onAction: () =>
                  AppRoutes.push(context, PetFormScreen(appState: appState)),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  itemCount: pets.length,
                  itemBuilder: (context, index) {
                    final pet = pets[index];
                    final accent = pet.species == Species.cat
                        ? AppTheme.catColor
                        : AppTheme.dogColor;
                    final colors = Theme.of(context).colorScheme;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: accent.withValues(alpha: 0.14),
                                  child: Icon(
                                    pet.species == Species.cat
                                        ? Icons.pets
                                        : Icons.pets_outlined,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              pet.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          if (pet.isActive) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: colors.primaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                'Active',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: colors.onPrimaryContainer,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${pet.species.label} • '
                                        '${pet.lifeStage.labelForSpecies(pet.species)} '
                                        '(${pet.formattedAge}) • ${pet.weightKg} kg',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (pet.allergies.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: pet.allergies
                                    .map(
                                      (a) => Chip(
                                        visualDensity: VisualDensity.compact,
                                        avatar: const Icon(
                                          Icons.warning_amber_rounded,
                                          size: 14,
                                          color: AppTheme.avoidColor,
                                        ),
                                        label: Text('Sensitivity: $a'),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                            if (pet.healthNotes.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Notes: ${pet.healthNotes}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (!pet.isActive)
                                  FilledButton.tonalIcon(
                                    onPressed: () =>
                                        appState.setActivePet(pet.id),
                                    icon: const Icon(Icons.check_circle_outline),
                                    label: const Text('Set active'),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: () => AppRoutes.push(
                                    context,
                                    PetFormScreen(
                                      appState: appState,
                                      existingPet: pet,
                                    ),
                                  ),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: const Text('Edit'),
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppTheme.toxicColor,
                                  ),
                                  onPressed: () => _confirmDelete(context, pet),
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
