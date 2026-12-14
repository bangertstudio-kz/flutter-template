import 'package:kit_app_info/kit_app_info.dart';
import 'package:material_ui/material_ui.dart';

class AppInfoTile extends StatelessWidget {
  const AppInfoTile({super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: AppInfo.load(),
    builder: (context, snap) => ListTile(
      title: const Text('kit_app_info'),
      subtitle: Text(snap.data?.label ?? '…'),
    ),
  );
}
