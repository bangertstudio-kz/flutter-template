import 'package:amplitude_flutter/amplitude.dart';
import 'package:amplitude_flutter/configuration.dart';
import 'package:amplitude_flutter/events/base_event.dart';
import 'package:amplitude_flutter/events/identify.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [Analytics] over Amplitude.
///
/// The SDK starts when this is constructed; events sent before it is ready
/// are queued by Amplitude, not dropped.
final class AmplitudeAnalytics implements Analytics {
  /// Creates the provider and starts Amplitude with [apiKey].
  AmplitudeAnalytics({required String apiKey})
    : _amplitude = Amplitude(Configuration(apiKey: apiKey));

  final Amplitude _amplitude;

  /// Waits for the SDK; throws a [StateError] when it failed to start.
  @override
  Future<void> initialize() async {
    if (!await _amplitude.isBuilt) throw StateError('Amplitude did not start');
  }

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _amplitude.track(BaseEvent(name, eventProperties: params));

  /// Sets the user id, and the email as a user property.
  @override
  Future<void> setUser(AnalyticsUser user) async {
    await _amplitude.setUserId(user.userId);
    if (user.email case final email?) {
      await _amplitude.identify(Identify()..set('email', email));
    }
  }

  /// Clears the user id and starts a new anonymous device id.
  @override
  Future<void> logout() => _amplitude.reset();
}
