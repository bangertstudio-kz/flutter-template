import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class MediaTile extends StatelessWidget {
  const MediaTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_media_picker',
    subtitle: 'Picks up to 3 photos from the gallery',
    action: 'Pick',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      final files = await c.mediaPicker.pickImages(max: 3);
      c.logger.info('Picked: ${files.map((f) => f.name).join(', ')}');
    },
  );
}
