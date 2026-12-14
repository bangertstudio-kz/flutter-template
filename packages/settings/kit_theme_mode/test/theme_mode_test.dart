import 'package:flutter_test/flutter_test.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:kit_theme_mode/kit_theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'ThemeModeController persists the mode and restores it on load',
    () async {
      final storage = MockKeyValueStorage();
      final first = ThemeModeController(storage);
      expect(first.value, ThemeMode.system);
      await first.set(ThemeMode.dark);

      final second = ThemeModeController(storage);
      await second.load();
      expect(second.value, ThemeMode.dark);
    },
  );
}
