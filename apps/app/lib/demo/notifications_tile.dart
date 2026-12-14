import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class NotificationsTile extends StatelessWidget {
  const NotificationsTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_local_notifications',
    subtitle: 'Schedules a notification in 10 seconds',
    action: 'In 10 s',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      if (!await c.notifications.requestPermission()) {
        c.logger.warning('Notifications: permission denied');
        return;
      }
      await c.notifications.schedule(
        id: 1,
        title: 'Template',
        body: 'Scheduled from the demo',
        at: DateTime.now().add(const Duration(seconds: 10)),
      );
    },
  );
}
