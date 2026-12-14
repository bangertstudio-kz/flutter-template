import 'package:kit_analytics/kit_analytics.dart';
import 'package:kit_logger/kit_logger.dart';
import 'package:test/test.dart';

final class _Throwing implements Analytics {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) =>
      Future.error(StateError('provider down'));

  @override
  Future<void> setUser(AnalyticsUser user) async {}

  @override
  Future<void> logout() async {}
}

void main() {
  group('MultiAnalytics', () {
    test('forwards logEvent to every child', () async {
      final a = MockAnalytics(), b = MockAnalytics();
      await MultiAnalytics([
        a,
        b,
      ], logger: MockLogger()).logEvent('open', {'from': 'push'});
      expect(a.events.single.name, 'open');
      expect(a.events.single.params, {'from': 'push'});
      expect(b.events.single.name, 'open');
    });

    test('logs a failing child and still reaches the others', () async {
      final logger = MockLogger();
      final ok = MockAnalytics();
      await MultiAnalytics([_Throwing(), ok], logger: logger).logEvent('open');
      expect(ok.events.single.name, 'open');
      expect(
        logger.entries.where((e) => e.level == LogLevel.error),
        hasLength(1),
      );
    });

    test('keeps its children unmodifiable', () {
      final multi = MultiAnalytics([MockAnalytics()], logger: MockLogger());
      expect(() => multi.children.add(MockAnalytics()), throwsUnsupportedError);
    });
  });
}
