import 'package:flutter_test/flutter_test.dart';
import 'package:kit_app_info/kit_app_info.dart';

void main() {
  group('AppInfo', () {
    AppInfo info(AppFlavor flavor) => AppInfo(
      appName: 'App',
      packageName: 'com.example.app',
      version: '1.2.0',
      buildNumber: '42',
      flavor: flavor,
    );

    test('label names a non-prod flavor', () {
      expect(info(AppFlavor.dev).label, '1.2.0 (42) dev');
    });

    test('label leaves prod out', () {
      expect(info(AppFlavor.prod).label, '1.2.0 (42)');
    });
  });
}
