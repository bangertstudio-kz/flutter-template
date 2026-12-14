import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class PurchasesTile extends StatelessWidget {
  const PurchasesTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_purchases',
    subtitle: 'Loads PRODUCT_IDS and premium status',
    action: 'Load',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      final ids = const AppEnv.fromDefines().productIdSet;
      final products = await c.purchases.products(ids);
      c.logger.info(
        'Products: ${products.map((p) => '${p.id} ${p.price}').join(', ')}; '
        'premium: ${await c.purchases.hasPremium()}',
      );
    },
  );
}
