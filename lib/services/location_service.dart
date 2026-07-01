import 'package:geolocator/geolocator.dart';

class LocationService {
  // ── GET CURRENT POSITION ─────────────────────────────────────────
  Future<Position?> getCurrentPosition() async {
    final permission = await _checkAndRequestPermission();
    if (!permission) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      return null;
    }
  }

  // ── REAL-TIME STREAM ─────────────────────────────────────────────
  Stream<Position> get positionStream {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }

  // ── ADDRESS FROM COORDINATES ─────────────────────────────────────
  // Geocoding hataya — crash fix ke liye
  Future<String?> getAddressFromCoordinates(
      double lat,
      double lng,
      ) async {
    // Simply coordinates return karo as string — geocoding crash fix
    return "$lat, $lng";
  }

  // ── PERMISSION HELPER ────────────────────────────────────────────
  Future<bool> _checkAndRequestPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return false;
      }

      if (permission == LocationPermission.deniedForever) return false;

      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> openSettings() => Geolocator.openLocationSettings();
}