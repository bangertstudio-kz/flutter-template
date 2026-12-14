import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:kit_geo/kit_geo.dart';

/// [GeoService] over geolocator (its own permission API, no
/// permission_handler).
final class GeolocatorGeoService implements GeoService {
  /// Creates the provider.
  const GeolocatorGeoService();

  /// How long [currentPosition] waits for a fix.
  static const _timeLimit = Duration(seconds: 30);

  @override
  Future<bool> requestPermission() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } on PermissionRequestInProgressException {
      return false;
    }
  }

  @override
  Future<GeoPoint?> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    if (!await requestPermission()) return null;
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on LocationServiceDisabledException {
      return null;
    } on PermissionDeniedException {
      return null;
    } on PositionUpdateException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
