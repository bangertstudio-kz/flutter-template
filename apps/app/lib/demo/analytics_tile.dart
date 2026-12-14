import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class AnalyticsTile extends StatelessWidget {
  const AnalyticsTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_analytics',
    subtitle: 'Sends demo_tap to every wired provider',
    action: 'Send',
    onPressed: (context) => DependencyProvider.of<AppContainer>(
      context,
      listen: false,
    ).analytics.logEvent('demo_tap', {'source': 'demo'}),
  );
}
