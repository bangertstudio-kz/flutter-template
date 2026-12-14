import 'package:kit_logger/kit_logger.dart';

import 'base_crash.dart';

/// Sends every call to all [children]. A child that throws is logged and
/// skipped: one broken provider never stops the others or the caller.
class MultiCrash extends BaseCrash {
  MultiCrash(this.children, {this.logger});

  final List<BaseCrash> children;
  final AppLogger? logger;

  void _each(String what, void Function(BaseCrash) call) {
    for (final child in children) {
      try {
        call(child);
      } catch (e, s) {
        logger?.error(
          '${child.runtimeType}.$what failed',
          error: e,
          stackTrace: s,
        );
      }
    }
  }

  @override
  Future<void> initialize() => Future.wait(
    children.map((child) async {
      try {
        await child.initialize();
      } catch (e, s) {
        logger?.error(
          '${child.runtimeType}.initialize failed',
          error: e,
          stackTrace: s,
        );
      }
    }),
  );

  @override
  void record(
    Object error,
    StackTrace? stack, [
    Map<String, Object?>? params,
  ]) => _each('record', (c) => c.record(error, stack, params));

  @override
  void setUser(CrashUser user) => _each('setUser', (c) => c.setUser(user));

  @override
  void logout() => _each('logout', (c) => c.logout());
}
