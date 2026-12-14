import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/kit_state.dart';

/// Answers each request with the completer queued for it.
class _QueuedRequest extends RequestNotifier<String, String> {
  _QueuedRequest({super.crash, super.failureMessage});

  final pending = <String, Completer<String>>{};
  var fetches = 0;

  @override
  Future<String> fetch(String params) {
    fetches++;
    return (pending[params] = Completer<String>()).future;
  }
}

void main() {
  group('RequestNotifier', () {
    test('publishes loading, then success', () async {
      final notifier = _QueuedRequest();
      final done = notifier.request('a');
      expect(notifier.value, isA<RequestLoading<String>>());
      notifier.pending['a']!.complete('A');
      await done;
      expect(notifier.value.dataOrNull, 'A');
    });

    test('keeps the previous data while reloading', () async {
      final notifier = _QueuedRequest();
      final first = notifier.request('a');
      notifier.pending['a']!.complete('A');
      await first;
      unawaited(notifier.request('b'));
      expect((notifier.value as RequestLoading<String>).data, 'A');
    });

    test('a failure becomes RequestError and is recorded', () async {
      final crash = MockCrashReporter();
      final notifier = _QueuedRequest(
        crash: crash,
        failureMessage: (error) => 'failed: $error',
      );
      final done = notifier.request('a');
      notifier.pending['a']!.completeError('down');
      await done;
      expect((notifier.value as RequestError<String>).message, 'failed: down');
      expect(crash.errors, ['down']);
    });

    test('the latest request wins over a slower earlier one', () async {
      final notifier = _QueuedRequest();
      final first = notifier.request('old');
      final second = notifier.request('new');
      notifier.pending['new']!.complete('NEW');
      await second;
      notifier.pending['old']!.complete('OLD');
      await first;
      expect(notifier.value.dataOrNull, 'NEW');
    });

    test('the same request after a failure is sent again', () async {
      final notifier = _QueuedRequest();
      final first = notifier.request('a');
      notifier.pending['a']!.completeError('down');
      await first;
      unawaited(notifier.request('a'));
      expect(notifier.fetches, 2);
    });

    test('the same request while in flight is not sent again', () async {
      final notifier = _QueuedRequest();
      final first = notifier.request('pay');
      final second = notifier.request('pay');
      notifier.pending['pay']!.complete('PAID');
      await Future.wait([first, second]);
      expect(notifier.fetches, 1);
      expect(notifier.value.dataOrNull, 'PAID');
    });
  });
}
