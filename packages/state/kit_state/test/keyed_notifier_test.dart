import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/kit_state.dart';

class _Lengths extends KeyedNotifier<int> {
  _Lengths({super.crash});

  var calls = 0;

  @override
  Future<int> fetch(String id) async {
    calls++;
    if (id.isEmpty) throw ArgumentError('empty id');
    return id.length;
  }
}

void main() {
  group('KeyedNotifier', () {
    test('an id never loaded is RequestInitial', () {
      expect(_Lengths().statusOf('a'), isA<RequestInitial<int>>());
    });

    test('keeps one state per id', () async {
      final notifier = _Lengths();
      await notifier.load('a');
      await notifier.load('abc');
      expect(notifier.statusOf('a').dataOrNull, 1);
      expect(notifier.statusOf('abc').dataOrNull, 3);
    });

    test('a failure is that id\'s RequestError and is recorded', () async {
      final crash = MockCrashReporter();
      final notifier = _Lengths(crash: crash);
      await notifier.load('');
      expect(notifier.statusOf(''), isA<RequestError<int>>());
      expect(crash.errors, hasLength(1));
    });

    test('reloadAll loads every id again', () async {
      final notifier = _Lengths();
      await notifier.load('a');
      await notifier.load('b');
      await notifier.reloadAll();
      expect(notifier.calls, 4);
    });
  });
}
