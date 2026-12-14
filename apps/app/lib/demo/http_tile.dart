import 'package:app/demo/demo_screen.dart';
import 'package:app/di/app_container.dart';
import 'package:depend/depend.dart';
import 'package:material_ui/material_ui.dart';

class HttpTile extends StatelessWidget {
  const HttpTile({super.key});

  @override
  Widget build(BuildContext context) => DemoTile(
    title: 'kit_http',
    subtitle: 'GET / on API_BASE_URL, result in the log',
    action: 'GET',
    onPressed: (context) async {
      final c = DependencyProvider.of<AppContainer>(context, listen: false);
      try {
        await c.http.get<Object?>('/', responseType: .plain);
      } on Object catch (e) {
        c.logger.warning('Demo GET failed: $e');
      }
    },
  );
}
