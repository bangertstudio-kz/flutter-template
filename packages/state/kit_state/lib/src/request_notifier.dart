import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/src/failure_message.dart';

/// The state of one request.
sealed class RequestState<T> {
  const RequestState();
}

/// No request has run yet.
class RequestInitial<T> extends RequestState<T> {
  /// Creates the initial state.
  const RequestInitial();
}

/// A request is in flight; [data] is the previous result, if any.
///
/// Paint it in the same arm as success to keep the old data on screen:
///
/// ```dart
/// RequestSuccess(:final data) || RequestLoading(data: final data?) => …
/// ```
class RequestLoading<T> extends RequestState<T> {
  /// Creates a loading state that keeps the previous [data].
  const RequestLoading(this.data);

  /// The previous result, or null when there was none.
  final T? data;
}

/// The request succeeded with [data].
class RequestSuccess<T> extends RequestState<T> {
  /// Creates a success holding [data].
  const RequestSuccess(this.data);

  /// The result.
  final T data;
}

/// The request failed.
class RequestError<T> extends RequestState<T> {
  /// Creates an error with the user-facing [message] and the [exception].
  const RequestError(this.message, [this.exception]);

  /// The sentence to show the user.
  final String message;

  /// What was thrown.
  final Object? exception;
}

/// Reads the data out of any [RequestState].
extension RequestStateData<T> on RequestState<T> {
  /// The data of a success, or the previous data of a loading state.
  T? get dataOrNull => switch (this) {
    RequestSuccess(:final data) => data,
    RequestLoading(:final data) => data,
    _ => null,
  };
}

/// A [ValueNotifier] that runs one request at a time and holds its result.
///
/// [P] is the request's arguments; use `Null` and `request(null)` for a
/// request that takes none.
abstract class RequestNotifier<T, P> extends ValueNotifier<RequestState<T>> {
  /// Creates a notifier in [RequestInitial].
  ///
  /// [analytics] receives [analyticsEvent], [crash] every failure, and
  /// [failureMessage] turns a failure into [RequestError.message].
  RequestNotifier({
    this._analytics,
    this._crash,
    this._failureMessage = defaultFailureMessage,
  }) : super(RequestInitial<T>());

  final Analytics? _analytics;
  final CrashReporter? _crash;
  final FailureMessage _failureMessage;

  /// Bumped by every [request]: a result whose run is no longer the latest
  /// is dropped.
  var _generation = 0;

  /// The latest run and its params, while it is in flight.
  (P, Future<void>)? _inFlight;

  /// The event each [request] logs, or null to log nothing.
  @protected
  String? get analyticsEvent => null;

  /// The parameters logged with [analyticsEvent]; nothing personal.
  @protected
  Map<String, Object>? analyticsParameters(P params) => null;

  /// Loads the data for [params]. The subclass calls its repository here.
  @protected
  Future<T> fetch(P params);

  /// Runs [fetch] with [params] and publishes the outcome.
  ///
  /// A call with the same [params] (`==`) as the run in flight joins it, so a
  /// double tap sends one request. A call with other params supersedes it:
  /// only the latest call's result is published. Never throws; a failure
  /// becomes [RequestError].
  Future<void> request(P params) {
    if (_inFlight case (final running, final future) when running == params) {
      return future;
    }
    final future = _run(params);
    _inFlight = (params, future);
    unawaited(
      future.whenComplete(() {
        if (_inFlight?.$2 == future) _inFlight = null;
      }),
    );
    return future;
  }

  Future<void> _run(P params) async {
    final generation = ++_generation;
    if ((analyticsEvent, _analytics) case (final event?, final analytics?)) {
      unawaited(analytics.logEvent(event, analyticsParameters(params)));
    }
    value = RequestLoading<T>(value.dataOrNull);
    try {
      final data = await fetch(params);
      if (generation == _generation) value = RequestSuccess<T>(data);
    } on Object catch (error, stackTrace) {
      if (generation != _generation) return;
      unawaited(Future.value(_crash?.record(error, stackTrace)));
      value = RequestError<T>(_failureMessage(error), error);
    }
  }
}
