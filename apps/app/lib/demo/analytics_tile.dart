import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Sends one event to every analytics provider.
class AnalyticsTile extends StatelessWidget {
  /// Creates the tile.
  const AnalyticsTile({super.key});

  static const _package = 'kit_analytics';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.analyticsHint,
      actions: [
        (
          label: l.actionSend,
          run: (context) => context.services.analytics.logEvent('demo_tap', {
            'source': 'demo',
          }),
        ),
      ],
    );
  }
}
