import 'package:geolocator/geolocator.dart';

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

/// [GeoService] over geolocator (its own permission API, no permission_handler).
class GeolocatorGeoService implements GeoService {
  const GeolocatorGeoService();

  @override
  Future<bool> requestPermission() async {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    return p == LocationPermission.always || p == LocationPermission.whileInUse;
  }

  @override
  Future<GeoPoint?> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    if (!await requestPermission()) return null;
    final p = await Geolocator.getCurrentPosition();
    return (latitude: p.latitude, longitude: p.longitude);
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
