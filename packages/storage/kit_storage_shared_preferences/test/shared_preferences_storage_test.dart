import 'package:flutter_test/flutter_test.dart';
import 'package:kit_storage_shared_preferences/kit_storage_shared_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesKeyValueStorage', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('round-trips a string and a bool', () async {
      final storage = await SharedPreferencesKeyValueStorage.create();
      await storage.setString('a', '1');
      await storage.setBool('b', true);
      expect(await storage.getString('a'), '1');
      expect(await storage.getBool('b'), isTrue);
    });

    test('remove deletes the value', () async {
      final storage = await SharedPreferencesKeyValueStorage.create();
      await storage.setString('a', '1');
      await storage.remove('a');
      expect(await storage.getString('a'), isNull);
    });

    test('reads values already on disk', () async {
      SharedPreferences.setMockInitialValues({'onboarding.done': true});
      final storage = await SharedPreferencesKeyValueStorage.create();
      expect(await storage.getBool('onboarding.done'), isTrue);
    });
  });
}
