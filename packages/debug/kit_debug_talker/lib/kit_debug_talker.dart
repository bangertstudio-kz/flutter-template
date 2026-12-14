import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The "Logs" row: Talker's log screen, with everything the app wrote
/// through `kit_logger_talker` (HTTP via LoggingInterceptor, analytics,
/// crashes, your own lines).
class TalkerDebugTool implements DebugTool {
  const TalkerDebugTool(this.talker, {this.title = 'Logs'});

  final Talker talker;

  @override
  final String title;

  @override
  IconData get icon => Icons.receipt_long;

  @override
  String? get subtitle => 'Talker';

  @override
  Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => TalkerScreen(talker: talker)));
}
