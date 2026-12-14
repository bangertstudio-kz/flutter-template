import 'package:flutter_test/flutter_test.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:kit_theme_mode/kit_theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ThemeModeController', () {
    test('persists the mode and restores it on load', () async {
      final storage = MockKeyValueStorage();
      await ThemeModeController(storage).set(ThemeMode.dark);

      final controller = ThemeModeController(storage);
      await controller.load();

      expect(controller.value, ThemeMode.dark);
    });
  });
}
