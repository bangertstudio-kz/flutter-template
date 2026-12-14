import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the current position (asks for permission).
class GeoTile extends StatelessWidget {
  /// Creates the tile.
  const GeoTile({super.key});

  static const _package = 'kit_geo';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.geoHint,
      actions: [
        (
          label: l.actionLocate,
          run: (context) async {
            final c = context.services;
            c.logger.info('Position: ${await c.geo.currentPosition()}');
          },
        ),
      ],
    );
  }
}
