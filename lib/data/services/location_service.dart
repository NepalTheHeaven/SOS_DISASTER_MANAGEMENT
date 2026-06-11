import 'package:geolocator/geolocator.dart';

import '../../core/errors/failures.dart';
import '../models/geo_location.dart';

/// Wrapper around geolocator (Module 5 - Location Service).
/// Handles permission flow and exposes current position + distance helpers.
class LocationService {
  const LocationService();

  /// Ensures location permission is granted, requesting it if needed.
  Future<void> _ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
          'Location services are turned off. Please enable them.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationException('Location permission was denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
          'Location permission is permanently denied. Enable it in settings.');
    }
  }

  /// Returns the device's current coordinates (without address resolution).
  Future<GeoLocation> getCurrentLocation() async {
    await _ensurePermission();
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return GeoLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      throw LocationException('Could not fetch your location: $e');
    }
  }

  /// Straight-line distance in kilometres between two points.
  double distanceKm(GeoLocation a, GeoLocation b) {
    final meters = Geolocator.distanceBetween(
      a.latitude,
      a.longitude,
      b.latitude,
      b.longitude,
    );
    return meters / 1000;
  }
}
