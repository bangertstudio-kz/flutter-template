import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for a store review, at most once per cooldown.
class ReviewTile extends StatelessWidget {
  /// Creates the tile.
  const ReviewTile({super.key});

  static const _package = 'kit_review';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.reviewHint,
      actions: [
        (
          label: l.actionAsk,
          run: (context) async {
            final c = context.services;
            c.logger.info('Review: can ask = ${await c.review.canAsk()}');
            await c.review.maybeAsk();
          },
        ),
      ],
    );
  }
}
