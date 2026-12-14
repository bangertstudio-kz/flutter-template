import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Records a handled error with every crash reporter.
class CrashTile extends StatelessWidget {
  /// Creates the tile.
  const CrashTile({super.key});

  static const _package = 'kit_crash';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.crashHint,
      actions: [
        (
          label: l.actionRecord,
          run: (context) async => context.services.crash.record(
            StateError('Demo error'),
            StackTrace.current,
          ),
        ),
      ],
    );
  }
}
