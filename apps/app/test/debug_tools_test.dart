import 'package:app/di/app_container.dart';
import 'package:app/env/app_env.dart';
import 'package:app/main.dart';
import 'package:depend/depend.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_debug_tools/kit_debug_tools.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the debug button opens Logs, Network and Routes in the app', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final c = (await tester.runAsync(
      () => buildAppContainer(const AppEnv(), platform: TargetPlatform.macOS),
    ))!;
    await tester.pumpWidget(
      DependencyProvider<AppContainer>(dependency: c, child: const App()),
    );
    await tester.pumpAndSettle();

    expect(
      [for (final t in c.debugTools) t.title],
      ['Logs', 'Network', 'Routes'],
    );
    for (final title in ['Logs', 'Network', 'Routes']) {
      await tester.tap(find.byType(DebugButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: title);
      App.navigatorKey.currentState!.popUntil((r) => r.isFirst);
      await tester.pumpAndSettle();
    }
  });
}
