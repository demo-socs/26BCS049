import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/empty_state.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compare protein & price')),
      body: EmptyState(
        icon: Icons.compare_arrows_outlined,
        title: 'Side-by-side comparison',
        message:
            'Selected products: ${appState.compareScans.length}. Scan products to compare dry-matter protein % and cost per 100g of protein.',
      ),
    );
  }
}
