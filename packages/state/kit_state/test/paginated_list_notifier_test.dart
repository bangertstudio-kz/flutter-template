import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/kit_state.dart';

/// Answers each page with the completer queued for its query and offset.
class _QueuedPages extends PaginatedListNotifier<int, String> {
  _QueuedPages({super.crash}) : super(limit: 2);

  final pending = <String, Completer<ListData<int>>>{};

  @override
  Future<ListData<int>> fetchPage(ListParams<String> page) =>
      (pending['${page.params}@${page.offset}'] = Completer()).future;
}

List<int> _items(ListState<int> state) =>
    (state as ListSuccess<int>).data.items;

void main() {
  group('PaginatedListNotifier', () {
    late _QueuedPages notifier;

    Future<void> loadFirstPage() async {
      final done = notifier.request('q');
      notifier.pending['q@0']!.complete(
        const ListData(items: [1, 2], hasNextPage: true),
      );
      await done;
    }

    setUp(() => notifier = _QueuedPages(crash: MockCrashReporter()));

    test('loadMore appends the next page', () async {
      await loadFirstPage();
      final more = notifier.loadMore();
      notifier.pending['q@2']!.complete(
        const ListData(items: [3], hasNextPage: false),
      );
      await more;
      expect(_items(notifier.value), [1, 2, 3]);
    });

    test('loadMore while already loading more is ignored', () async {
      await loadFirstPage();
      unawaited(notifier.loadMore());
      unawaited(notifier.loadMore());
      expect(notifier.pending.keys, ['q@0', 'q@2']);
    });

    test('a failed loadMore is recorded and keeps the list', () async {
      final crash = MockCrashReporter();
      notifier = _QueuedPages(crash: crash);
      await loadFirstPage();
      final more = notifier.loadMore();
      notifier.pending['q@2']!.completeError('down');
      await more;
      expect(crash.errors, ['down']);
      expect(_items(notifier.value), [1, 2]);
      expect((notifier.value as ListSuccess<int>).loadingMore, isFalse);
    });

    test('the latest request wins over a slower earlier one', () async {
      final old = notifier.request('old');
      final latest = notifier.request('new');
      notifier.pending['new@0']!.complete(
        const ListData(items: [9], hasNextPage: false),
      );
      await latest;
      notifier.pending['old@0']!.complete(
        const ListData(items: [1], hasNextPage: false),
      );
      await old;
      expect(_items(notifier.value), [9]);
      expect(notifier.currentParams, 'new');
    });

    test('a loadMore started before a refresh is dropped', () async {
      await loadFirstPage();
      final more = notifier.loadMore();
      final refresh = notifier.refresh();
      notifier.pending['q@0']!.complete(
        const ListData(items: [5, 6], hasNextPage: true),
      );
      await refresh;
      notifier.pending['q@2']!.complete(
        const ListData(items: [3], hasNextPage: false),
      );
      await more;
      expect(_items(notifier.value), [5, 6]);
    });
  });
}
