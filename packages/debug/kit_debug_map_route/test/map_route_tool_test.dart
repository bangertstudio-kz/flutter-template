import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_map_route/kit_debug_map_route.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';

class _Home extends StatelessWidget {
  const _Home();
  @override
  Widget build(BuildContext context) => const Text('home');
}

class _Registry extends MRouteRegistry {
  final home = MRouteItem<void, _Home>.page(
    category: 'main',
    page: const _Home(),
  );

  @override
  List<MRouteItem<dynamic, Widget>> get routes => [home];

  @override
  List<MRouteEdge> get edges => const [];
}

void main() {
  group('MapRouteDebugTool', () {
    testWidgets('opens the route map', (tester) async {
      final tool = MapRouteDebugTool(_Registry());
      await tester.pumpWidget(
        MaterialApp(
          // map_route is built on package:flutter/material.
          localizationsDelegates: flutterMaterialLocalizations,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => tool.open(context),
              child: Text(tool.title),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Routes'));
      await tester.pumpAndSettle();
      expect(find.byType(MapRouteScreen), findsOneWidget);
    });
  });
}
