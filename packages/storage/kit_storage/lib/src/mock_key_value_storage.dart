import 'package:kit_storage/src/key_value_storage.dart';

/// An in-memory [KeyValueStorage] for tests and the mock container.
final class MockKeyValueStorage implements KeyValueStorage {
  final _values = <String, Object>{};

  @override
  Future<String?> getString(String key) async => _values[key] as String?;

  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;

  @override
  Future<bool?> getBool(String key) async => _values[key] as bool?;

  @override
  Future<void> setBool(String key, bool value) async => _values[key] = value;

  @override
  Future<void> remove(String key) async => _values.remove(key);
}
