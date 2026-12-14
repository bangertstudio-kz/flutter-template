import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_storage_secure/kit_storage_secure.dart';

void main() {
  group('SecureKeyValueStorage', () {
    test('round-trips a string and a bool', () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = SecureKeyValueStorage();
      await storage.setString('token', 'abc');
      await storage.setBool('flag', true);
      expect(await storage.getString('token'), 'abc');
      expect(await storage.getBool('flag'), isTrue);
    });

    test('reads a value that is not true or false as a null bool', () async {
      FlutterSecureStorage.setMockInitialValues({'flag': 'yes'});
      expect(await const SecureKeyValueStorage().getBool('flag'), isNull);
    });

    test('remove deletes the value', () async {
      FlutterSecureStorage.setMockInitialValues({'token': 'abc'});
      const storage = SecureKeyValueStorage();
      await storage.remove('token');
      expect(await storage.getString('token'), isNull);
    });
  });
}
