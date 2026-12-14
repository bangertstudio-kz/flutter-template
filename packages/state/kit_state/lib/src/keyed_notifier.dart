import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/src/request_notifier.dart';

/// A notifier that keeps one [RequestState] per id where [RequestNotifier]
/// keeps one in all: a day's entries, a month's moods.
///
/// App-scoped and shared by every screen that asks, so a load for one id
/// never waits on or drops a load for another. Each screen reads its own
/// entry with [statusOf] and rebuilds on it.
abstract class KeyedNotifier<T>
    extends ValueNotifier<Map<String, RequestState<T>>> {
  KeyedNotifier({this._crash}) : super(const {});

  /// Where a failed [fetch] is reported.
  final CrashReporter? _crash;

  /// Reads [id]'s entry. The subclass forwards it to its repository.
  @protected
  Future<T> fetch(String id);

  /// [id]'s entry; one never asked about reads as [RequestInitial].
  RequestState<T> statusOf(String id) => value[id] ?? RequestInitial<T>();

  /// Runs [fetch] for [id] and publishes the outcome. A no-op while a load
  /// for the same id is in flight.
  Future<void> load(String id) async {
    final current = statusOf(id);
    if (current is RequestLoading<T>) return;
    publish(
      id,
      RequestLoading<T>(current is RequestSuccess<T> ? current.data : null),
    );
    try {
      publish(id, RequestSuccess<T>(await fetch(id)));
    } catch (error, stackTrace) {
      _crash?.record(error, stackTrace, {'id': id});
      publish(id, RequestError<T>(failureMessage(error), error));
    }
  }

  /// Reloads every id already asked about - after a write that may touch any.
  Future<void> reloadAll() => Future.wait(value.keys.toList().map(load));

  /// A new map every time: [ValueNotifier] compares by identity.
  @protected
  void publish(String id, RequestState<T> state) {
    value = {...value, id: state};
  }
}
