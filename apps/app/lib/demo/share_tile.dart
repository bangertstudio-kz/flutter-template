import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class ShareTile extends StatelessWidget {
  const ShareTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_share',
    subtitle: 'Shares a link via the system sheet',
    action: 'Share',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      final box = context.findRenderObject() as RenderBox?;
      final outcome = await c.share.shareLink(
        Uri.parse('https://flutter.dev'),
        origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
      c.logger.info('Share: $outcome');
    },
  );
}
