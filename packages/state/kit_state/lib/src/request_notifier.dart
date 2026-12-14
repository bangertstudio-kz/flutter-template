import 'package:flutter/foundation.dart';
import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_crash/kit_crash.dart';
import 'package:kit_state/src/params.dart';

/// The state of a single request. [RequestSuccess] always carries data;
/// [RequestLoading] carries whatever was there before the run started, so a
/// screen can keep painting the old answer instead of a blank while a refresh
/// is in flight.
sealed class RequestState<T> {
  const RequestState();
}

/// Before the first request runs.
class RequestInitial<T> extends RequestState<T> {
  const RequestInitial();
}

/// A run is in flight. [data] is the previous result, or null when there was
/// none. Screens paint it in the same arm as success:
///
/// ```dart
/// RequestSuccess(:final data) || RequestLoading(data: final data?) => …
/// ```
class RequestLoading<T> extends RequestState<T> {
  const RequestLoading(this.data);

  final T? data;
}

class RequestSuccess<T> extends RequestState<T> {
  const RequestSuccess(this.data);
  final T data;
}

/// The request failed: the sentence to show, and what was thrown.
class RequestError<T> extends RequestState<T> {
  const RequestError(this.message, [this.exception]);

  final String message;
  final Object? exception;
}

extension RequestStateData<T> on RequestState<T> {
  /// The answer to paint: the success, or what a reload still carries.
  T? get dataOrNull => switch (this) {
    RequestSuccess(:final data) => data,
    RequestLoading(:final data) => data,
    _ => null,
  };
}

/// A [ValueNotifier] that runs one request and holds its result.
///
/// [P] is the query-specific arguments - use `Null` for a request that takes
/// none and drive it with `request(null)`.
abstract class RequestNotifier<T, P extends Params?>
    extends ValueNotifier<RequestState<T>> {
  RequestNotifier({this._analytics, this._crash}) : super(RequestInitial<T>());

  /// Where [analyticsEvent] is reported. Null for requests nobody tracks.
  final Analytics? _analytics;

  /// Where a failed [fetch] is reported.
  final CrashReporter? _crash;

  /// The event every [request] reports, or null to report nothing. Only the
  /// requests that matter name one.
  @protected
  String? get analyticsEvent => null;

  /// What of [params] travels with [analyticsEvent]. Strings and numbers
  /// only, and nothing personal: never a note's text.
  @protected
  Map<String, Object?>? analyticsParameters(P params) => null;

  /// Runs the request. The subclass forwards it to its repository.
  @protected
  Future<T> fetch(P params);

  /// Runs [fetch] with [params] and publishes the outcome. A no-op while a
  /// previous run is still in flight.
  Future<void> request(P params) async {
    final current = value;
    if (current is RequestLoading) return;
    if ((analyticsEvent, _analytics) case (final event?, final analytics?)) {
      analytics.logEvent(event, analyticsParameters(params));
    }
    value = RequestLoading<T>(
      current is RequestSuccess<T> ? current.data : null,
    );
    try {
      value = RequestSuccess<T>(await fetch(params));
    } catch (error, stackTrace) {
      _crash?.record(error, stackTrace);
      value = RequestError<T>(failureMessage(error), error);
    }
  }
}

/// The sentence a failure is shown as. Apps replace it at startup to map
/// their own errors (e.g. `HttpFailure`) to localized text.
String Function(Object error) failureMessage = (_) =>
    'Something went wrong. Try again.';
