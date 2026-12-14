import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kit_storage/kit_storage.dart';

void main() {
  test(
    'MockKeyValueStorage round-trips string and bool, remove clears',
    () async {
      final KeyValueStorage s = MockKeyValueStorage();
      await s.setString('a', '1');
      await s.setBool('b', true);
      expect(await s.getString('a'), '1');
      expect(await s.getBool('b'), true);
      await s.remove('a');
      await s.remove('b');
      expect(await s.getString('a'), isNull);
      expect(await s.getBool('b'), isNull);
    },
  );

  test('SecureKeyValueStorage reads a non-bool value as null', () async {
    FlutterSecureStorage.setMockInitialValues({'flag': 'yes'});
    final s = SecureKeyValueStorage();
    expect(await s.getBool('flag'), isNull);
  });
}
