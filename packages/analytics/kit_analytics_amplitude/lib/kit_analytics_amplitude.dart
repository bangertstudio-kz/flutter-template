import 'package:amplitude_flutter/amplitude.dart';
import 'package:amplitude_flutter/configuration.dart';
import 'package:amplitude_flutter/events/base_event.dart';
import 'package:amplitude_flutter/events/identify.dart';
import 'package:kit_analytics/kit_analytics.dart';

/// [BaseAnalytics] over Amplitude.
class AmplitudeAnalytics extends BaseAnalytics {
  AmplitudeAnalytics({required this.apiKey});

  final String apiKey;
  Amplitude? _amplitude;

  @override
  Future<void> initialize() async {
    final amplitude = Amplitude(Configuration(apiKey: apiKey));
    await amplitude.isBuilt;
    _amplitude = amplitude;
  }

  @override
  Future<void> logEvent(String name, [Map<String, Object?>? params]) async {
    await _amplitude?.track(BaseEvent(name, eventProperties: params));
  }

  @override
  Future<void> setUser(AnalyticsUser user) async {
    await _amplitude?.setUserId(user.userId);
    if (user.email case final email?) {
      await _amplitude?.identify(Identify()..set('email', email));
    }
  }

  @override
  Future<void> logout() async => _amplitude?.setUserId(null);
}
