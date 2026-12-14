import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peek/peek.dart';

/// The "Network" row: every call Peek recorded, with headers, bodies,
/// timings, and export as cURL / HAR.
final class PeekDebugTool implements DebugTool {
  /// Creates the row for [peek].
  const PeekDebugTool(this.peek, {this.title = 'Network'});

  /// The Peek instance whose calls are shown.
  final Peek peek;

  @override
  final String title;

  @override
  IconData get icon => Icons.swap_vert;

  @override
  String? get subtitle => 'Peek';

  @override
  Future<void> open(BuildContext context) => showPeek(context, peek: peek);
}
