import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Picks photos from the gallery.
class MediaTile extends StatelessWidget {
  /// Creates the tile.
  const MediaTile({super.key});

  static const _package = 'kit_media_picker';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.mediaHint,
      actions: [
        (
          label: l.actionPick,
          run: (context) async {
            final c = context.services;
            final files = await c.mediaPicker.pickImages(limit: 3);
            c.logger.info('Picked: ${files.map((f) => f.name).join(', ')}');
          },
        ),
      ],
    );
  }
}
