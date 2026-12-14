import 'package:kit_debug_tools/src/debug_tool.dart';
import 'package:material_ui/material_ui.dart';

/// What the debug button opens: a row per [DebugTool].
class DebugScreen extends StatelessWidget {
  const DebugScreen({required this.tools, this.title = 'Debug', super.key});

  final List<DebugTool> tools;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      children: [
        for (final tool in tools)
          ListTile(
            leading: Icon(tool.icon),
            title: Text(tool.title),
            subtitle: switch (tool.subtitle) {
              final s? => Text(s),
              null => null,
            },
            trailing: const Icon(Icons.chevron_right),
            onTap: () => tool.open(context),
          ),
      ],
    ),
  );
}
