import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class CrashTile extends StatelessWidget {
  const CrashTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_crash',
    subtitle: 'Records a handled test error',
    action: 'Record',
    onPressed: (context) => DependencyProvider.of<AppContainer>(
      context,
      listen: false,
    ).crash.record(StateError('Demo error'), StackTrace.current),
  );
}
