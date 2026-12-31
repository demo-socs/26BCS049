import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/empty_state.dart';

class PetsScreen extends StatelessWidget {
  const PetsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pet profiles')),
      body: EmptyState(
        icon: Icons.pets_outlined,
        title: 'Dogs & Cats',
        message:
            'Saved profiles: ${appState.pets.length}. Add dog or cat profiles with age, weight, and allergies for personalized suitability checks.',
      ),
    );
  }
}
