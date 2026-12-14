import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Writes one line to the log.
class LoggerTile extends StatelessWidget {
  /// Creates the tile.
  const LoggerTile({super.key});

  static const _package = 'kit_logger';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.loggerHint,
      actions: [
        (
          label: l.actionLog,
          run: (context) async =>
              context.services.logger.info('Hello from the demo'),
        ),
      ],
    );
  }
}
