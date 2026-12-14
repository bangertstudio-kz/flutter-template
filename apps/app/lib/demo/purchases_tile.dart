import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the store products and the premium status.
class PurchasesTile extends StatelessWidget {
  /// Creates the tile.
  const PurchasesTile({super.key});

  static const _package = 'kit_purchases';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.purchasesHint,
      actions: [
        (
          label: l.actionLoad,
          run: (context) async {
            final c = context.services;
            final products = await c.purchases.products(c.productIds);
            final premium = await c.purchases.hasPremium();
            c.logger.info(
              'Products: ${products.map((p) => '${p.id} ${p.price}').join(', ')}; '
              'premium: $premium',
            );
          },
        ),
      ],
    );
  }
}
