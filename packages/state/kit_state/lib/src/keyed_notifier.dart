import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/src/failure_message.dart';
import 'package:kit_state/src/request_notifier.dart';

/// A [ValueNotifier] that keeps one [RequestState] per id.
///
/// Usually app-scoped and shared by every screen: a load for one id never
/// waits on or drops a load for another. Each screen reads its id with
/// [statusOf].
abstract class KeyedNotifier<T>
    extends ValueNotifier<Map<String, RequestState<T>>> {
  /// Creates a notifier with no ids.
  ///
  /// [crash] receives every failure, and [failureMessage] turns a failure
  /// into [RequestError.message].
  KeyedNotifier({this._crash, this._failureMessage = defaultFailureMessage})
    : super(const {});

  final CrashReporter? _crash;
  final FailureMessage _failureMessage;

  /// Loads the data for [id]. The subclass calls its repository here.
  @protected
  Future<T> fetch(String id);

  /// The state of [id]; [RequestInitial] for an id never loaded.
  RequestState<T> statusOf(String id) => value[id] ?? RequestInitial<T>();

  /// Runs [fetch] for [id] and publishes the outcome.
  ///
  /// Does nothing while a load for the same id is in flight. Never throws;
  /// a failure becomes [RequestError].
  Future<void> load(String id) async {
    final current = statusOf(id);
    if (current is RequestLoading<T>) return;
    publish(id, RequestLoading<T>(current.dataOrNull));
    try {
      publish(id, RequestSuccess<T>(await fetch(id)));
    } on Object catch (error, stackTrace) {
      unawaited(
        Future.value(_crash?.record(error, stackTrace, params: {'id': id})),
      );
      publish(id, RequestError<T>(_failureMessage(error), error));
    }
  }

  /// Reloads every id loaded so far, e.g. after a write that may touch any.
  Future<void> reloadAll() => Future.wait(value.keys.toList().map(load));

  /// Sets the state of [id], in a new map so listeners are notified.
  @protected
  void publish(String id, RequestState<T> state) {
    value = {...value, id: state};
  }
}
