import 'package:kit_debug_map_route/kit_debug_map_route.dart';
import 'package:kit_navigation/kit_navigation.dart';
import 'package:material_ui/material_ui.dart';

import 'demo_screen.dart';

/// Every screen of the app for the "Routes" debug tool (map_route). Add a
/// line per screen, and an edge per way from one to another.
class DemoRoutes extends MRouteRegistry {
  final home = MRouteItem<void, DemoScreen>.page(
    category: 'demo',
    page: const DemoScreen(),
  );

  final notFound = MRouteItem<void, NotFoundScreen>(
    category: 'system',
    builder: (context, _) =>
        NotFoundScreen(onHome: () => Navigator.of(context).pop()),
  );

  @override
  List<MRouteItem<dynamic, Widget>> get routes => [home, notFound];

  @override
  List<MRouteEdge> get edges => [MRouteEdge(home, notFound)];
}
