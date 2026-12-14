import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/src/params.dart';
import 'package:kit_state/src/request_notifier.dart';

/// The state of a paginated list. [ListLoading] carries the page that was on
/// screen before the load started, so a list keeps painting the old items.
sealed class ListState<T> {
  const ListState();
}

class ListInitial<T> extends ListState<T> {
  const ListInitial();
}

class ListLoading<T> extends ListState<T> {
  const ListLoading(this.data);

  final ListData<T>? data;
}

class ListSuccess<T> extends ListState<T> {
  const ListSuccess(this.data, {this.loadingMore = false});

  final ListData<T> data;

  /// A next page is being appended below the items already shown.
  final bool loadingMore;

  ListSuccess<T> copyWith({ListData<T>? data, bool? loadingMore}) =>
      ListSuccess<T>(
        data ?? this.data,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

class ListError<T> extends ListState<T> {
  const ListError(this.message, [this.exception]);

  final String message;
  final Object? exception;
}

/// A [ValueNotifier] that loads a list one page at a time.
///
/// Drive it with [request] (a new query from the first page), [refresh]
/// (reload the current query) and [loadMore] (append the next page).
abstract class PaginatedListNotifier<T, P extends Params>
    extends ValueNotifier<ListState<T>> {
  PaginatedListNotifier({this.limit = 20, this._crash})
    : super(ListInitial<T>());

  /// Where a failed page is reported.
  final CrashReporter? _crash;

  final int limit;

  ListParams<P>? _params;

  P? get currentParams => _params?.params;

  @protected
  Future<ListData<T>> fetchPage(ListParams<P> params);

  /// Notifies synchronously: from `initState` call it in a post-frame
  /// callback.
  Future<void> request(P params) {
    _params = ListParams<P>(offset: 0, limit: limit, params: params);
    return _load();
  }

  /// Reloads the current query from the first page. A no-op before any
  /// [request].
  Future<void> refresh() async {
    final params = _params;
    if (params == null) return;
    _params = ListParams<P>(offset: 0, limit: limit, params: params.params);
    return _load();
  }

  Future<void> _load() async {
    final current = value;
    value = ListLoading<T>(switch (current) {
      ListSuccess<T>(:final data) => data,
      ListLoading<T>(:final data) => data,
      _ => null,
    });
    try {
      value = ListSuccess<T>(await fetchPage(_params!));
    } on Object catch (error, stackTrace) {
      _crash?.record(error, stackTrace);
      value = ListError<T>(failureMessage(error), error);
    }
  }

  /// Appends the next page. A no-op unless the list is loaded, has more, and
  /// is not already paging. A failure quietly drops the flag.
  Future<void> loadMore() async {
    final params = _params;
    final current = value;
    if (params == null ||
        current is! ListSuccess<T> ||
        !current.data.hasNextPage ||
        current.loadingMore) {
      return;
    }
    value = current.copyWith(loadingMore: true);
    _params = ListParams<P>(
      offset: current.data.items.length,
      limit: limit,
      params: params.params,
    );
    try {
      final next = await fetchPage(_params!);
      value = ListSuccess<T>(
        ListData<T>(
          items: [...current.data.items, ...next.items],
          hasNextPage: next.hasNextPage,
          maxCount: next.maxCount,
        ),
      );
    } on Object {
      value = current.copyWith(loadingMore: false);
    }
  }
}
