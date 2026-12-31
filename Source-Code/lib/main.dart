import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/app_state.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final appState = AppState(storage: storage);
  await appState.load();
  runApp(PawScanApp(appState: appState));
}
