import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_state/kit_state.dart';

void main() {
  group('NotifierScope', () {
    testWidgets('of rebuilds on change, read does not', (tester) async {
      final counter = ValueNotifier(0);
      var ofBuilds = 0;
      var readBuilds = 0;
      await tester.pumpWidget(
        NotifierScope<ValueNotifier<int>>(
          notifier: counter,
          child: Column(
            children: [
              Builder(
                builder: (context) {
                  ofBuilds++;
                  NotifierScope.of<ValueNotifier<int>>(context);
                  return const SizedBox();
                },
              ),
              Builder(
                builder: (context) {
                  readBuilds++;
                  NotifierScope.read<ValueNotifier<int>>(context);
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      );
      counter.value = 1;
      await tester.pump();
      expect(ofBuilds, 2);
      expect(readBuilds, 1);
    });
  });

  group('MultiScope', () {
    testWidgets('puts the first wrapper outermost', (tester) async {
      final a = ValueNotifier('a');
      final b = ValueNotifier(1);
      late String seenA;
      late int seenB;
      await tester.pumpWidget(
        MultiScope(
          wrappers: [
            (child) =>
                NotifierScope<ValueNotifier<String>>(notifier: a, child: child),
            (child) =>
                NotifierScope<ValueNotifier<int>>(notifier: b, child: child),
          ],
          child: Builder(
            builder: (context) {
              seenA = NotifierScope.read<ValueNotifier<String>>(context).value;
              seenB = NotifierScope.read<ValueNotifier<int>>(context).value;
              return const SizedBox();
            },
          ),
        ),
      );
      expect((seenA, seenB), ('a', 1));
      expect(
        find.ancestor(
          of: find.byType(NotifierScope<ValueNotifier<int>>),
          matching: find.byType(NotifierScope<ValueNotifier<String>>),
        ),
        findsOneWidget,
      );
    });
  });
}
