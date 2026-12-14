import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One GET to the backend; the call shows in the log and in Peek.
class HttpTile extends StatelessWidget {
  /// Creates the tile.
  const HttpTile({super.key});

  static const _package = 'kit_http';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.httpHint,
      actions: [
        (
          label: l.actionGet,
          run: (context) =>
              context.services.http.get<Object?>('/', responseType: .plain),
        ),
      ],
    );
  }
}
