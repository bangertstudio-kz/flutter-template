/// [KeyValueStorage] over flutter_secure_storage.
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kit_storage/kit_storage.dart';

/// A [KeyValueStorage] over the Keychain / Keystore, for tokens and secrets.
///
/// Values are stored as strings; [getBool] returns null for anything other
/// than `true` or `false`.
final class SecureKeyValueStorage implements KeyValueStorage {
  /// Creates a storage over the platform's secure store.
  const SecureKeyValueStorage();

  static const _storage = FlutterSecureStorage(
    // The login keychain on macOS: the data-protection one needs a
    // keychain-access-groups entitlement and a signing team, and fails with
    // -34018 without them.
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<String?> getString(String key) => _storage.read(key: key);

  @override
  Future<void> setString(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<bool?> getBool(String key) async =>
      bool.tryParse(await _storage.read(key: key) ?? '', caseSensitive: false);

  @override
  Future<void> setBool(String key, bool value) =>
      _storage.write(key: key, value: '$value');

  @override
  Future<void> remove(String key) => _storage.delete(key: key);
}
