import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shares a link through the system sheet.
class ShareTile extends StatelessWidget {
  /// Creates the tile.
  const ShareTile({super.key});

  static const _package = 'kit_share';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.shareHint,
      actions: [
        (
          label: l.actionShare,
          run: (context) async {
            final c = context.services;
            // iPad anchors the share sheet to the row.
            final box = context.findRenderObject() as RenderBox?;
            final outcome = await c.share.shareLink(
              Uri.parse('https://flutter.dev'),
              origin: box == null
                  ? null
                  : box.localToGlobal(Offset.zero) & box.size,
            );
            c.logger.info('Share: $outcome');
          },
        ),
      ],
    );
  }
}
