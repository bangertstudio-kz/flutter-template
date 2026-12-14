import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';

class _Tool implements DebugTool {
  int opened = 0;
  @override
  IconData get icon => Icons.list;
  @override
  String get title => 'Logs';
  @override
  String? get subtitle => 'Talker';
  @override
  Future<void> open(BuildContext context) async => opened++;
}

Widget _app(List<DebugTool> tools) {
  final key = GlobalKey<NavigatorState>();
  return MaterialApp(
    navigatorKey: key,
    builder: (context, child) =>
        DebugOverlay(tools: tools, navigatorKey: key, child: child!),
    home: const Scaffold(body: Text('home')),
  );
}

void main() {
  testWidgets('no tools: no button', (tester) async {
    await tester.pumpWidget(_app(const []));
    expect(find.byType(DebugButton), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the button opens the debug screen once; a row opens its tool', (
    tester,
  ) async {
    final tool = _Tool();
    await tester.pumpWidget(_app([tool]));

    await tester.tap(find.byType(DebugButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DebugButton));
    await tester.pumpAndSettle();
    expect(find.byType(DebugScreen), findsOneWidget);

    await tester.tap(find.text('Logs'));
    expect(tool.opened, 1);
  });
}
