import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:kit_storage/kit_storage.dart';

/// [KeyValueStorage] over the Keychain / Keystore, for tokens and secrets.
final class SecureKeyValueStorage extends KeyValueStorage {
  SecureKeyValueStorage()
    : _storage = const FlutterSecureStorage(
        // The login keychain on macOS: the data-protection one wants a
        // keychain-access-groups entitlement and a signing team, and fails
        // with -34018 without them. iOS keeps its default Keychain.
        mOptions: MacOsOptions(usesDataProtectionKeychain: false),
      );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> getString(String key) => _storage.read(key: key);

  @override
  Future<void> setString(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<bool?> getBool(String key) async =>
      switch ((await _storage.read(key: key))?.toLowerCase()) {
        'true' => true,
        'false' => false,
        _ => null,
      };

  @override
  Future<void> setBool(String key, bool value) =>
      _storage.write(key: key, value: value.toString());

  @override
  Future<void> remove(String key) => _storage.delete(key: key);
}
