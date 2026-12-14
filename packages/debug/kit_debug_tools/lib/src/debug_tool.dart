import 'package:material_ui/material_ui.dart';

/// One row of the debug screen: what it is, and how to open it.
abstract interface class DebugTool {
  IconData get icon;
  String get title;

  /// A second line, e.g. the library behind it.
  String? get subtitle;

  /// Opens the tool; [context] is inside the app's navigator.
  Future<void> open(BuildContext context);
}
