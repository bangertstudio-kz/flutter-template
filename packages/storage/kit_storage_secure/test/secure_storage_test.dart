import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_storage_secure/kit_storage_secure.dart';

void main() {
  test('SecureKeyValueStorage reads a non-bool value as null', () async {
    FlutterSecureStorage.setMockInitialValues({'flag': 'yes'});
    final s = SecureKeyValueStorage();
    expect(await s.getBool('flag'), isNull);
  });
}
