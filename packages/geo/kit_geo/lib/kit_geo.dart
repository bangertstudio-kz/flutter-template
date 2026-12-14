/// A point on the map.
typedef GeoPoint = ({double latitude, double longitude});

/// Location permission and the current position.
abstract interface class GeoService {
  /// Asks when undecided; true when the app may read the location now.
  Future<bool> requestPermission();

  /// The current position, or null without permission or with location off.
  Future<GeoPoint?> current();

  /// Opens the app's settings, for a permission denied for good.
  Future<void> openSettings();
}
