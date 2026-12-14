/// String and bool values by key.
///
/// Read a key with the getter of the type it was written with: what the other
/// getter does is up to the provider (shared preferences and the mock throw a
/// [TypeError]).
abstract interface class KeyValueStorage {
  /// Returns the string stored under [key], or null when there is none.
  Future<String?> getString(String key);

  /// Stores [value] under [key].
  Future<void> setString(String key, String value);

  /// Returns the bool stored under [key], or null when there is none.
  Future<bool?> getBool(String key);

  /// Stores [value] under [key].
  Future<void> setBool(String key, bool value);

  /// Deletes the value under [key], if any.
  Future<void> remove(String key);
}
