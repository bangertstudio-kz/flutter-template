import 'package:flutter_test/flutter_test.dart';
import 'package:kit_locale/kit_locale.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('LocaleController', () {
    const supportedLocales = [Locale('en'), Locale('ru')];

    test('restores a saved supported locale', () async {
      final storage = MockKeyValueStorage();
      await LocaleController(storage, supportedLocales).set(const Locale('ru'));

      final controller = LocaleController(storage, supportedLocales);
      await controller.load();

      expect(controller.value, const Locale('ru'));
    });

    test('ignores a saved locale that is no longer supported', () async {
      final storage = MockKeyValueStorage();
      await storage.setString('kit_locale.locale', 'kk');

      final controller = LocaleController(storage, supportedLocales);
      await controller.load();

      expect(controller.value, isNull);
    });
  });
}
