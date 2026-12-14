/// [KeyValueStorage] over shared_preferences.
library;

import 'package:kit_storage/kit_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [KeyValueStorage] over [SharedPreferences]: plain, unencrypted values.
final class SharedPreferencesKeyValueStorage implements KeyValueStorage {
  /// Creates a storage over [_prefs].
  const SharedPreferencesKeyValueStorage(this._prefs);

  /// Creates a storage over the app's [SharedPreferences] instance.
  static Future<SharedPreferencesKeyValueStorage> create() async =>
      SharedPreferencesKeyValueStorage(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  @override
  Future<String?> getString(String key) async => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<bool?> getBool(String key) async => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
