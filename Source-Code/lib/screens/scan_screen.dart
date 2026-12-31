import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/empty_state.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final ocrReady = appState.ocrService.isCameraOcrAvailable;
    return Scaffold(
      appBar: AppBar(title: const Text('Scan food label')),
      body: EmptyState(
        icon: Icons.document_scanner_outlined,
        title: 'OCR & Label Scanner',
        message: ocrReady
            ? 'Capture a photo or paste ingredient text to analyze warnings offline.'
            : 'Architecture ready. On-device OCR engine and manual paste workflow will be connected next.',
      ),
    );
  }
}
