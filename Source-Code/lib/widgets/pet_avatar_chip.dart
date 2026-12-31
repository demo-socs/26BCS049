import 'package:material_ui/material_ui.dart';

import '../models/pet_profile.dart';

class PetAvatarChip extends StatelessWidget {
  const PetAvatarChip({
    super.key,
    required this.pet,
    required this.onTap,
  });

  final PetProfile? pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = pet;
    if (current == null) {
      return ActionChip(
        avatar: const Icon(Icons.add_circle_outline, size: 18),
        label: const Text('Add pet profile'),
        onPressed: onTap,
      );
    }
    return ActionChip(
      avatar: Icon(
        current.species == Species.cat ? Icons.pets : Icons.pets_outlined,
        size: 18,
      ),
      label: Text(
        '${current.name} • ${current.lifeStage.labelForSpecies(current.species)}',
      ),
      onPressed: onTap,
    );
  }
}
