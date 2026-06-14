import 'package:geolocator/geolocator.dart';

class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  static const LocationSettings _locationSettings = LocationSettings(
    accuracy: LocationAccuracy.bestForNavigation,
    distanceFilter: 10,
  );

  Future<bool> isLocationServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> requestPermission() async {
    if (!await isLocationServiceEnabled()) {
      return LocationPermission.denied;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: _locationSettings,
    );
  }

  Future<bool> ensurePermission() async {
    final permission = await requestPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      if (!await isLocationServiceEnabled()) {
        return null;
      }

      if (!await ensurePermission()) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );
    } catch (_) {
      return null;
    }
  }

  Future<Position?> getLastKnownPosition() async {
    try {
      if (!await isLocationServiceEnabled()) {
        return null;
      }

      if (!await ensurePermission()) {
        return null;
      }

      final position = await Geolocator.getLastKnownPosition();
      return position ?? await getCurrentPosition();
    } catch (_) {
      return null;
    }
  }
}