import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/kit_state.dart';

class _Counter extends RequestNotifier<int, Null> {
  _Counter({super.crash});
  Object? fail;
  int n = 0;
  @override
  Future<int> fetch(Null params) async {
    if (fail case final e?) throw e;
    return ++n;
  }
}

class _Q extends Params {
  const _Q();
}

class _Pages extends PaginatedListNotifier<int, _Q> {
  _Pages() : super(limit: 2);
  int calls = 0;
  Completer<ListData<int>>? pending;
  @override
  Future<ListData<int>> fetchPage(ListParams<_Q> params) {
    calls++;
    if (params.offset == 0) {
      return Future.value(const ListData(items: [1, 2], hasNextPage: true));
    }
    return (pending = Completer()).future;
  }
}

void main() {
  test('RequestNotifier: fetch throws -> RequestError, crash recorded, loading kept old data', () async {
    final crash = MockCrashReporter();
    final n = _Counter(crash: crash);
    await n.request(null);
    expect(n.value, isA<RequestSuccess<int>>());

    final err = StateError('down');
    n.fail = err;
    final seen = <RequestState<int>>[];
    n.addListener(() => seen.add(n.value));
    await n.request(null);
    expect((seen.first as RequestLoading<int>).data, 1);
    expect(n.value, isA<RequestError<int>>());
    expect(crash.errors, [err]);
  });

  test(
    'PaginatedListNotifier.loadMore while already loading more is ignored',
    () async {
      final p = _Pages();
      await p.request(const _Q());
      unawaited(p.loadMore());
      unawaited(p.loadMore());
      expect(p.calls, 2);
      p.pending!.complete(const ListData(items: [3], hasNextPage: false));
      await Future<void>.delayed(Duration.zero);
      expect((p.value as ListSuccess<int>).data.items, [1, 2, 3]);
    },
  );
}
