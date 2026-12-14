import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// An app-bar button that opens the Talker log screen. Renders nothing in
/// release builds unless [enabled] says otherwise.
class DebugButton extends StatelessWidget {
  const DebugButton({
    super.key,
    required this.talker,
    this.enabled = kDebugMode,
  });

  final Talker talker;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Logs',
      icon: const Icon(Icons.bug_report_outlined),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => TalkerScreen(talker: talker)),
      ),
    );
  }
}
