import 'package:cloud_firestore/cloud_firestore.dart';

/// Reusable location value object stored on SOS requests, reports, and helpers.
/// Persists a Firestore [GeoPoint] for geo-queries plus a human-readable address.
class GeoLocation {
  const GeoLocation({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  final double latitude;
  final double longitude;
  final String? address;

  factory GeoLocation.fromMap(Map<String, dynamic> map) {
    final point = map['geoPoint'] as GeoPoint?;
    return GeoLocation(
      latitude: point?.latitude ?? (map['lat'] as num?)?.toDouble() ?? 0,
      longitude: point?.longitude ?? (map['lng'] as num?)?.toDouble() ?? 0,
      address: map['address'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'geoPoint': GeoPoint(latitude, longitude),
        'lat': latitude,
        'lng': longitude,
        'address': address,
      };

  GeoLocation copyWith({double? latitude, double? longitude, String? address}) {
    return GeoLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
    );
  }
}
