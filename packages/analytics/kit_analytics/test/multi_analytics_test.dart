import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:test/test.dart';

class _Recording extends BaseAnalytics {
  final events = <String>[];
  @override
  void initialize() {}
  @override
  void logEvent(String name, [Map<String, Object?>? params]) =>
      events.add(name);
  @override
  void setUser(AnalyticsUser user) {}
  @override
  void logout() {}
}

class _Throwing extends _Recording {
  @override
  void logEvent(String name, [Map<String, Object?>? params]) =>
      throw StateError('provider down');
}

void main() {
  test('MultiAnalytics forwards logEvent to every child', () async {
    final a = _Recording(), b = _Recording();
    await MultiAnalytics([a, b]).logEvent('open');
    expect(a.events, ['open']);
    expect(b.events, ['open']);
  });

  test(
    'MultiAnalytics: a throwing child does not stop others or propagate',
    () async {
      final logger = MockAppLogger();
      final ok = _Recording();
      await MultiAnalytics([_Throwing(), ok], logger: logger).logEvent('open');
      expect(ok.events, ['open']);
      expect(logger.entries.where((e) => e.level == 'error'), hasLength(1));
    },
  );
}
