import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:material_ui/material_ui.dart';

final class _Tool implements DebugTool {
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

/// A navigator whose push fails, as one that is mid-navigation would.
final class _ThrowingNavigator extends NavigatorState {
  @override
  Future<T?> push<T extends Object?>(Route<T> route) =>
      throw StateError('push failed');
}

/// Hands out a [_ThrowingNavigator] once, then the real one.
// ignore: must_be_immutable, a test switch, never compared as a key
final class _FailOnceKey extends LabeledGlobalKey<NavigatorState> {
  _FailOnceKey() : super(null);

  bool fail = false;

  @override
  NavigatorState? get currentState {
    if (!fail) return super.currentState;
    fail = false;
    return _ThrowingNavigator();
  }
}

Widget _app(List<DebugTool> tools, {GlobalKey<NavigatorState>? key}) {
  final navigatorKey = key ?? GlobalKey<NavigatorState>();
  return MaterialApp(
    navigatorKey: navigatorKey,
    builder: (context, child) =>
        DebugOverlay(tools: tools, navigatorKey: navigatorKey, child: child!),
    home: const Scaffold(body: Text('home')),
  );
}

void main() {
  group('DebugOverlay', () {
    testWidgets('shows no button without tools', (tester) async {
      await tester.pumpWidget(_app(const []));
      expect(find.byType(DebugButton), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('DebugButton', () {
    testWidgets('opens the debug screen once; a row opens its tool', (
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

    testWidgets('opens again after a push that threw', (tester) async {
      final key = _FailOnceKey();
      await tester.pumpWidget(_app([_Tool()], key: key));

      key.fail = true;
      final errors = <Object>[];
      await runZonedGuarded(
        () => tester.tap(find.byType(DebugButton)),
        (e, _) => errors.add(e),
      );
      await tester.pumpAndSettle();
      expect(errors.single, isA<StateError>());

      await tester.tap(find.byType(DebugButton));
      await tester.pumpAndSettle();
      expect(find.byType(DebugScreen), findsOneWidget);
    });
  });
}
