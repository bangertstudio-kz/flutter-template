import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for push permission and logs the token.
class PushTile extends StatelessWidget {
  /// Creates the tile.
  const PushTile({super.key});

  static const _package = 'kit_push_notification';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.pushHint,
      actions: [
        (
          label: l.actionAsk,
          run: (context) async {
            final c = context.services;
            final permission = await c.push.requestPermission();
            final token = await c.push.token();
            c.logger.info(
              'Push (${c.push.provider.name}): $permission, $token',
            );
          },
        ),
      ],
    );
  }
}
