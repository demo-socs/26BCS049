import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/safety_badge.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.appState});

  final AppState? appState;

  @override
  Widget build(BuildContext context) {
    final scans = appState?.scans ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Scan history')),
      body: scans.isEmpty
          ? const EmptyState(
              icon: Icons.history_outlined,
              title: 'No saved calculations',
              message: 'Scanned pet foods are saved offline here automatically.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: scans.length,
              itemBuilder: (context, index) {
                final scan = scans[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      scan.productName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Score ${scan.suitabilityScore}/100 • ${scan.warningCount} warnings',
                    ),
                    trailing: SafetyBadge.forVerdict(
                      scan.suitabilityVerdict,
                      compact: true,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
