import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';
import 'geo_location.dart';

/// Maps to: sosRequests/{sosId}  (Module 3 - Guest & registered SOS)
class SosRequestModel {
  const SosRequestModel({
    required this.sosId,
    required this.userType,
    required this.displayName,
    required this.emergencyType,
    required this.location,
    this.userId,
    this.status = SosStatus.active,
    this.createdAt,
  });

  final String sosId;
  final UserType userType;
  final String displayName;
  final String emergencyType;
  final GeoLocation location;
  final String? userId;
  final SosStatus status;
  final DateTime? createdAt;

  bool get isGuest => userType == UserType.guest;

  factory SosRequestModel.fromMap(String sosId, Map<String, dynamic> map) {
    return SosRequestModel(
      sosId: sosId,
      userType: UserType.fromString(map['userType'] as String?),
      displayName: map['displayName'] as String? ?? 'Unknown User',
      emergencyType: map['emergencyType'] as String? ?? 'General',
      location: GeoLocation.fromMap(
          (map['location'] as Map<String, dynamic>?) ?? const {}),
      userId: map['userId'] as String?,
      status: SosStatus.fromString(map['status'] as String?),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userType': userType.value,
        'displayName': displayName,
        'emergencyType': emergencyType,
        'location': location.toMap(),
        'userId': userId,
        'status': status.value,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
