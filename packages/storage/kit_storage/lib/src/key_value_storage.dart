import 'dart:async';

/// String and bool values by key. Implementations decide where they live.
abstract class KeyValueStorage {
  FutureOr<void> setString(String key, String value);
  FutureOr<String?> getString(String key);
  FutureOr<void> remove(String key);
  FutureOr<bool?> getBool(String key);
  FutureOr<void> setBool(String key, bool value);
}
