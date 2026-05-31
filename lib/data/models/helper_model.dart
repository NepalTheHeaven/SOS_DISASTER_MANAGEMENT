import 'package:cloud_firestore/cloud_firestore.dart';

import 'geo_location.dart';

/// Maps to: helpers/{helperId}  (Module 11 - Nearby Helper Service)
/// Note: map rendering is intentionally excluded; this model powers the
/// list + filter views (distance, availability, police verification).
class HelperModel {
  const HelperModel({
    required this.helperId,
    required this.userId,
    required this.name,
    required this.phone,
    required this.location,
    this.isAvailable = true,
    this.isPoliceVerified = false,
    this.skills = const [],
    this.rating = 0,
    this.helpCount = 0,
    this.photoUrl,
    this.about,
    this.distanceKm,
  });

  final String helperId;
  final String userId;
  final String name;
  final String phone;
  final GeoLocation location;
  final bool isAvailable;
  final bool isPoliceVerified;
  final List<String> skills;
  final double rating;
  final int helpCount;
  final String? photoUrl;
  final String? about;

  /// Computed client-side after a distance calculation; not persisted.
  final double? distanceKm;

  factory HelperModel.fromMap(String helperId, Map<String, dynamic> map) {
    return HelperModel(
      helperId: helperId,
      userId: map['userId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      location: GeoLocation.fromMap(
          (map['location'] as Map<String, dynamic>?) ?? const {}),
      isAvailable: map['isAvailable'] as bool? ?? true,
      isPoliceVerified: map['isPoliceVerified'] as bool? ?? false,
      skills: (map['skills'] as List<dynamic>?)?.cast<String>() ?? const [],
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      helpCount: map['helpCount'] as int? ?? 0,
      photoUrl: map['photoUrl'] as String?,
      about: map['about'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'phone': phone,
        'location': location.toMap(),
        'isAvailable': isAvailable,
        'isPoliceVerified': isPoliceVerified,
        'skills': skills,
        'rating': rating,
        'helpCount': helpCount,
        'photoUrl': photoUrl,
        'about': about,
      };

  HelperModel copyWith({double? distanceKm}) {
    return HelperModel(
      helperId: helperId,
      userId: userId,
      name: name,
      phone: phone,
      location: location,
      isAvailable: isAvailable,
      isPoliceVerified: isPoliceVerified,
      skills: skills,
      rating: rating,
      helpCount: helpCount,
      photoUrl: photoUrl,
      about: about,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}
