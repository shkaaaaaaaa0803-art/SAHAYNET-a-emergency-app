import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Handles GPS location permissions and fetching current/live position.
class LocationService {
  // ─────────────────────────────────────────────────────────────────
  // REQUEST PERMISSION & GET CURRENT POSITION (one-shot)
  // ─────────────────────────────────────────────────────────────────
  Future<Position?> getCurrentPosition() async {
    final permission = await _checkAndRequestPermission();
    if (!permission) return null;

    try {
      // In newer versions of geolocator, accuracy is passed directly 
      // or via LocationSettings as a positional argument.
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────
  // REAL-TIME LOCATION STREAM
  // ─────────────────────────────────────────────────────────────────
  Stream<Position> get positionStream {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // update every 10 metres
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // REVERSE GEOCODE: coordinates → human-readable address
  // ─────────────────────────────────────────────────────────────────
  Future<String?> getAddressFromCoordinates(
      double lat,
      double lng,
      ) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return null;

      final p = placemarks.first;
      final parts = [
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
      ].where((s) => s != null && s.isNotEmpty).toList();

      return parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────
  // PERMISSION HELPER
  // ─────────────────────────────────────────────────────────────────
  Future<bool> _checkAndRequestPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }

    if (permission == LocationPermission.deniedForever) return false;

    return true;
  }

  // ─────────────────────────────────────────────────────────────────
  // OPEN DEVICE LOCATION SETTINGS
  // ─────────────────────────────────────────────────────────────────
  Future<void> openSettings() => Geolocator.openLocationSettings();
}
