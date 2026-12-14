import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class BiometricsTile extends StatelessWidget {
  const BiometricsTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_biometrics',
    subtitle: 'Face ID / Touch ID / fingerprint check',
    action: 'Check',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      final ok =
          await c.biometrics.isAvailable() &&
          await c.biometrics.authenticate('Confirm it is you');
      c.logger.info('Biometrics passed: $ok');
    },
  );
}
