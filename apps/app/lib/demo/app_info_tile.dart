import 'package:app/generated/app_localizations.dart';
import 'package:kit_app_info/kit_app_info.dart';
import 'package:material_ui/material_ui.dart';

/// Version, build and flavor.
class AppInfoTile extends StatelessWidget {
  /// Creates the tile.
  const AppInfoTile({super.key});

  static const _package = 'kit_app_info';

  // Read once: the tile rebuilds on every theme or language change.
  static final _info = AppInfo.load();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _info,
    builder: (context, snap) {
      final label = snap.data?.label;
      return ListTile(
        title: const Text(_package),
        subtitle: Text(label ?? AppLocalizations.of(context).loading),
      );
    },
  );
}
