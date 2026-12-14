import 'package:shared_preferences/shared_preferences.dart';

import 'package:kit_storage/kit_storage.dart';

/// [KeyValueStorage] over [SharedPreferences]: plain, unencrypted values.
final class SharedKeyValueStorage extends KeyValueStorage {
  SharedKeyValueStorage(this._prefs);

  /// Over the app's [SharedPreferences] instance.
  static Future<SharedKeyValueStorage> create() async =>
      SharedKeyValueStorage(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
