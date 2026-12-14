import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class GeoTile extends StatelessWidget {
  const GeoTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_geo',
    subtitle: 'Reads the current position',
    action: 'Locate',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      c.logger.info('Position: ${await c.geo.current()}');
    },
  );
}
