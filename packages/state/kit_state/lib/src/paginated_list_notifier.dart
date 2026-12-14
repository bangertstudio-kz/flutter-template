import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/src/failure_message.dart';
import 'package:kit_state/src/list_params.dart';

/// The state of a paginated list.
sealed class ListState<T> {
  const ListState();
}

/// No page has been requested yet.
class ListInitial<T> extends ListState<T> {
  /// Creates the initial state.
  const ListInitial();
}

/// The first page is loading; [data] is what was on screen before, if any.
class ListLoading<T> extends ListState<T> {
  /// Creates a loading state that keeps the previous [data].
  const ListLoading(this.data);

  /// The pages shown before the load started, or null.
  final ListData<T>? data;
}

/// The pages loaded so far.
class ListSuccess<T> extends ListState<T> {
  /// Creates a success holding [data].
  const ListSuccess(this.data, {this.loadingMore = false});

  /// The pages loaded so far.
  final ListData<T> data;

  /// Whether the next page is being appended.
  final bool loadingMore;
}

/// The first page failed to load.
class ListError<T> extends ListState<T> {
  /// Creates an error with the user-facing [message] and the [exception].
  const ListError(this.message, [this.exception]);

  /// The sentence to show the user.
  final String message;

  /// What was thrown.
  final Object? exception;
}

/// A [ValueNotifier] that loads a list one page of [limit] items at a time.
///
/// [request] starts a new query from the first page, [refresh] reloads the
/// current one, and [loadMore] appends the next page.
abstract class PaginatedListNotifier<T, P> extends ValueNotifier<ListState<T>> {
  /// Creates a notifier in [ListInitial].
  ///
  /// [crash] receives every failure, and [failureMessage] turns a failure
  /// into [ListError.message].
  PaginatedListNotifier({
    this.limit = 20,
    this._crash,
    this._failureMessage = defaultFailureMessage,
  }) : super(ListInitial<T>());

  /// The page size.
  final int limit;

  final CrashReporter? _crash;
  final FailureMessage _failureMessage;

  /// The first page of the current query; null before any [request].
  ListParams<P>? _firstPage;

  /// Bumped by every first-page load: a result whose load is no longer the
  /// latest is dropped, and so is a [loadMore] that started before it.
  var _generation = 0;

  /// The arguments of the current query; null before any [request].
  P? get currentParams => _firstPage?.params;

  /// Loads the page that [page] describes. The subclass calls its repository
  /// here.
  @protected
  Future<ListData<T>> fetchPage(ListParams<P> page);

  /// Starts a new query for [params] from the first page.
  ///
  /// Notifies synchronously: from `initState`, call it after the first frame.
  /// Supersedes any load in flight. Never throws; a failure becomes
  /// [ListError].
  Future<void> request(P params) {
    _firstPage = ListParams<P>(offset: 0, limit: limit, params: params);
    return _load();
  }

  /// Reloads the current query from the first page; does nothing before any
  /// [request].
  Future<void> refresh() async {
    if (_firstPage == null) return;
    return _load();
  }

  /// Appends the next page.
  ///
  /// Does nothing unless the list is loaded, has a next page and is not
  /// already loading one. A failure is reported to the crash reporter and
  /// leaves the list as it was.
  Future<void> loadMore() async {
    final firstPage = _firstPage;
    final current = value;
    if (firstPage == null ||
        current is! ListSuccess<T> ||
        !current.data.hasNextPage ||
        current.loadingMore) {
      return;
    }
    final generation = _generation;
    value = ListSuccess<T>(current.data, loadingMore: true);
    try {
      final next = await fetchPage(
        ListParams<P>(
          offset: current.data.items.length,
          limit: limit,
          params: firstPage.params,
        ),
      );
      if (generation != _generation) return;
      value = ListSuccess<T>(
        ListData<T>(
          items: [...current.data.items, ...next.items],
          hasNextPage: next.hasNextPage,
          maxCount: next.maxCount,
        ),
      );
    } on Object catch (error, stackTrace) {
      if (generation != _generation) return;
      unawaited(Future.value(_crash?.record(error, stackTrace)));
      value = current;
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    value = ListLoading<T>(switch (value) {
      ListSuccess<T>(:final data) || ListLoading<T>(:final data?) => data,
      _ => null,
    });
    try {
      final page = await fetchPage(_firstPage!);
      if (generation == _generation) value = ListSuccess<T>(page);
    } on Object catch (error, stackTrace) {
      if (generation != _generation) return;
      unawaited(Future.value(_crash?.record(error, stackTrace)));
      value = ListError<T>(_failureMessage(error), error);
    }
  }
}
