/// Location: permission and the current position behind [GeoService].
/// Providers live in `kit_geo_<provider>`.
library;

/// A point on the map.
typedef GeoPoint = ({double latitude, double longitude});

/// Location permission and the current position.
abstract interface class GeoService {
  /// Asks for permission when undecided; returns whether the app may read
  /// the location now. Never throws.
  Future<bool> requestPermission();

  /// Returns the current position, asking for permission first when
  /// undecided. Never throws: null without permission, with location off,
  /// or when no fix comes in time.
  Future<GeoPoint?> currentPosition();

  /// Opens the app's settings, for a permission denied for good.
  Future<void> openSettings();
}
