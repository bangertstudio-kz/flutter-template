import 'package:geolocator/geolocator.dart';
import 'package:kit_geo/kit_geo.dart';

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
