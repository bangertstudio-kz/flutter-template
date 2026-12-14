import 'package:app/demo/demo_screen.dart';
import 'package:kit_debug_map_route/kit_debug_map_route.dart';
import 'package:material_ui/material_ui.dart';

/// Every screen of the app for the "Routes" debug tool (map_route). Add a
/// line per screen, and an edge per way from one to another.
class DemoRoutes extends MRouteRegistry {
  /// The demo screen, the only one.
  final home = MRouteItem<void, DemoScreen>.page(
    category: 'demo',
    page: const DemoScreen(),
  );

  @override
  List<MRouteItem<dynamic, Widget>> get routes => [home];

  @override
  List<MRouteEdge> get edges => const [];
}
