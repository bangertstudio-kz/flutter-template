import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class LoggerTile extends StatelessWidget {
  const LoggerTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_logger',
    subtitle: 'Writes an info line to Talker',
    action: 'Log',
    onPressed: (context) => DependencyProvider.of<AppContainer>(
      context,
      listen: false,
    ).logger.info('Hello from the demo'),
  );
}
