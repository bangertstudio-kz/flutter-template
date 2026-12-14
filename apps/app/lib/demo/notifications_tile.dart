import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Schedules a local notification.
class NotificationsTile extends StatelessWidget {
  /// Creates the tile.
  const NotificationsTile({super.key});

  static const _package = 'kit_notifications';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.notificationsHint,
      actions: [
        (
          label: l.actionSchedule,
          run: (context) async {
            final c = context.services;
            if (!await c.notifications.requestPermission()) {
              c.logger.warning('Notifications: permission denied');
              return;
            }
            await c.notifications.schedule(
              id: 1,
              title: l.appTitle,
              body: l.notificationsBody,
              at: DateTime.now().add(const Duration(seconds: 10)),
            );
          },
        ),
      ],
    );
  }
}
