import 'package:flutter_test/flutter_test.dart';
import 'package:kit_locale/kit_locale.dart';
import 'package:kit_storage/kit_storage.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const supported = [Locale('en'), Locale('ru')];

  test('LocaleController restores a saved supported locale', () async {
    final storage = MockKeyValueStorage();
    await LocaleController(storage, supported).set(const Locale('ru'));
    final c = LocaleController(storage, supported);
    await c.load();
    expect(c.value, const Locale('ru'));
  });

  test(
    'LocaleController ignores a saved locale that is no longer supported',
    () async {
      final storage = MockKeyValueStorage()
        ..setString('kit_locale.locale', 'kk');
      final c = LocaleController(storage, supported);
      await c.load();
      expect(c.value, isNull);
    },
  );
}
