import 'dart:async';

import 'package:kit_analytics/src/base_analytics.dart';
import 'package:kit_logger/kit_logger.dart';

/// Sends every call to all [children] at once. A child that throws is logged
/// and skipped: one broken provider never stops the others or the caller.
class MultiAnalytics extends Analytics {
  MultiAnalytics(this.children, {this.logger});

  final List<Analytics> children;
  final Logger? logger;

  Future<void> _all(String what, FutureOr<void> Function(Analytics) call) =>
      Future.wait(
        children.map((child) async {
          try {
            await call(child);
          } catch (e, s) {
            logger?.error(
              '${child.runtimeType}.$what failed',
              error: e,
              stackTrace: s,
            );
          }
        }),
      );

  @override
  Future<void> initialize() => _all('initialize', (c) => c.initialize());

  @override
  Future<void> logEvent(String name, [Map<String, Object?>? params]) =>
      _all('logEvent', (c) => c.logEvent(name, params));

  @override
  Future<void> setUser(AnalyticsUser user) =>
      _all('setUser', (c) => c.setUser(user));

  @override
  Future<void> logout() => _all('logout', (c) => c.logout());
}
