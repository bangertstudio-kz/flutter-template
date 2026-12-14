import 'package:material_ui/material_ui.dart';

/// One row of the debug screen: what it is, and how to open it.
abstract interface class DebugTool {
  /// The row's leading icon.
  IconData get icon;

  /// The row's title.
  String get title;

  /// A second line, e.g. the library behind it.
  String? get subtitle;

  /// Opens the tool; [context] is inside the app's navigator.
  Future<void> open(BuildContext context);
}
