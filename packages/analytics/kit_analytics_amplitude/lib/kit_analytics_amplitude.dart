import 'package:amplitude_flutter/amplitude.dart';
import 'package:amplitude_flutter/configuration.dart';
import 'package:amplitude_flutter/events/base_event.dart';
import 'package:amplitude_flutter/events/identify.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [Analytics] over Amplitude.
///
/// The SDK starts on the first call ([initialize] at startup), not when this
/// is constructed; events sent before it is ready are queued by Amplitude.
final class AmplitudeAnalytics implements Analytics {
  /// Creates the provider for [apiKey]; nothing talks to the SDK yet.
  AmplitudeAnalytics({required this._apiKey});

  final String _apiKey;

  // Lazy: the Amplitude constructor opens its platform channel.
  late final Amplitude _amplitude = Amplitude(Configuration(apiKey: _apiKey));

  /// Waits for the SDK; throws a [StateError] when it failed to start.
  @override
  Future<void> initialize() async {
    if (!await _amplitude.isBuilt) throw StateError('Amplitude did not start');
  }

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      _amplitude.track(BaseEvent(name, eventProperties: params));

  /// Sets the user id, and the attributes as user properties.
  @override
  Future<void> setUser(AnalyticsUser user) async {
    await _amplitude.setUserId(user.userId);
    if (user.attributes case final attributes?) {
      final identify = Identify();
      for (final MapEntry(:key, :value) in attributes.entries) {
        identify.set(key, value);
      }
      await _amplitude.identify(identify);
    }
  }

  /// Clears the user id and starts a new anonymous device id.
  @override
  Future<void> logout() => _amplitude.reset();
}
