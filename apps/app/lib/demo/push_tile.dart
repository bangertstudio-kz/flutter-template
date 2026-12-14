import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class PushTile extends StatelessWidget {
  const PushTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_push_notification',
    subtitle: 'Asks for permission, logs the token',
    action: 'Ask',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      final permission = await c.push.requestPermission();
      c.logger.info('Push: $permission, token ${await c.push.token()}');
    },
  );
}
