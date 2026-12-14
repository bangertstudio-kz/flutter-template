import 'package:kit_storage/kit_storage.dart';
import 'package:test/test.dart';

void main() {
  group('MockKeyValueStorage', () {
    test('round-trips a string and a bool', () async {
      final storage = MockKeyValueStorage();
      await storage.setString('a', '1');
      await storage.setBool('b', true);
      expect(await storage.getString('a'), '1');
      expect(await storage.getBool('b'), isTrue);
    });

    test('remove deletes the value', () async {
      final storage = MockKeyValueStorage();
      await storage.setString('a', '1');
      await storage.remove('a');
      expect(await storage.getString('a'), isNull);
    });

    test('a key holds one type, like the real providers', () async {
      final storage = MockKeyValueStorage();
      await storage.setBool('flag', true);
      await storage.setString('flag', 'yes');
      expect(await storage.getString('flag'), 'yes');
      await expectLater(storage.getBool('flag'), throwsA(isA<TypeError>()));
    });
  });
}
