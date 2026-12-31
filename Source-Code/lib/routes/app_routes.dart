import 'package:material_ui/material_ui.dart';

abstract final class AppRoutes {
  static Future<T?> push<T>(BuildContext context, Widget screen) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => screen),
    );
  }
}
