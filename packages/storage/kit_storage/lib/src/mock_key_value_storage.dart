import 'package:kit_storage/src/key_value_storage.dart';

/// In-memory [KeyValueStorage] for tests and the mock container.
final class MockKeyValueStorage extends KeyValueStorage {
  final _strings = <String, String>{};
  final _bools = <String, bool>{};

  @override
  String? getString(String key) => _strings[key];

  @override
  void setString(String key, String value) => _strings[key] = value;

  @override
  bool? getBool(String key) => _bools[key];

  @override
  void setBool(String key, bool value) => _bools[key] = value;

  @override
  void remove(String key) {
    _strings.remove(key);
    _bools.remove(key);
  }
}
