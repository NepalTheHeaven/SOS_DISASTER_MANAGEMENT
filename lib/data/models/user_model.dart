import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';

/// Maps to: users/{uid}  (Module 2 - User Profile Service)
class UserModel {
  const UserModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    this.email,
    this.role = UserRole.citizen,
    this.verificationStatus = VerificationStatus.notSubmitted,
    this.isVerified = false,
    this.photoUrl,
    this.fcmToken,
    this.createdAt,
  });

  final String uid;
  final String fullName;
  final String phone;
  final String? email;
  final UserRole role;
  final VerificationStatus verificationStatus;
  final bool isVerified;
  final String? photoUrl;
  final String? fcmToken;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isHelper => role == UserRole.helper;

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      fullName: map['fullName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String?,
      role: UserRole.fromString(map['role'] as String?),
      verificationStatus:
          VerificationStatus.fromString(map['verificationStatus'] as String?),
      isVerified: map['isVerified'] as bool? ?? false,
      photoUrl: map['photoUrl'] as String?,
      fcmToken: map['fcmToken'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'role': role.value,
        'verificationStatus': verificationStatus.value,
        'isVerified': isVerified,
        'photoUrl': photoUrl,
        'fcmToken': fcmToken,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? email,
    UserRole? role,
    VerificationStatus? verificationStatus,
    bool? isVerified,
    String? photoUrl,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isVerified: isVerified ?? this.isVerified,
      photoUrl: photoUrl ?? this.photoUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt,
    );
  }
}
