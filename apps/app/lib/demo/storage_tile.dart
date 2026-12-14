import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Writes, reads and removes a key in both storages.
class StorageTile extends StatelessWidget {
  /// Creates the tile.
  const StorageTile({super.key});

  static const _package = 'kit_storage';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.storageHint,
      actions: [
        (
          label: l.actionTry,
          run: (context) async {
            final c = context.services;
            for (final (name, storage) in [
              ('prefs', c.storage),
              ('secure', c.secureStorage),
            ]) {
              await storage.setString('demo', 'hello');
              c.logger.info('$name: ${await storage.getString('demo')}');
              await storage.remove('demo');
            }
          },
        ),
      ],
    );
  }
}
