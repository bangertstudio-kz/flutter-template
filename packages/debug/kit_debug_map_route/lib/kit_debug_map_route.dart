import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:map_route/map_route.dart';
import 'package:material_ui/material_ui.dart';

// The app declares its MRouteRegistry with these.
export 'package:map_route/map_route.dart';

/// The "Routes" row: every screen of [registry] as a list, grouped list and
/// graph (map_route); tap one to open it with test arguments.
class MapRouteDebugTool implements DebugTool {
  const MapRouteDebugTool(this.registry, {this.title = 'Routes'});

  final MRouteRegistry registry;

  @override
  final String title;

  @override
  IconData get icon => Icons.account_tree_outlined;

  @override
  String? get subtitle => 'map_route';

  @override
  Future<void> open(BuildContext context) =>
      MapRouteScreen(registry: registry).view(context);
}
