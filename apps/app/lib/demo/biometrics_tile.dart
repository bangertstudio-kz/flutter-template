import 'package:app/demo/demo_tile.dart';
import 'package:app/di/app_container.dart';
import 'package:app/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for Face ID / Touch ID / a fingerprint.
class BiometricsTile extends StatelessWidget {
  /// Creates the tile.
  const BiometricsTile({super.key});

  static const _package = 'kit_biometrics';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DemoTile(
      package: _package,
      hint: l.biometricsHint,
      actions: [
        (
          label: l.actionCheck,
          run: (context) async {
            final c = context.services;
            final ok =
                await c.biometrics.isAvailable() &&
                await c.biometrics.authenticate(l.biometricsReason);
            c.logger.info('Biometrics passed: $ok');
          },
        ),
      ],
    );
  }
}
