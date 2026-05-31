import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';

/// Maps to: helperApplications/{uid}  (Module 12 - Helper Application Service)
class HelperApplicationModel {
  const HelperApplicationModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.applicationId,
    this.policePermissionLetterUrl,
    this.status = ApplicationStatus.pending,
    this.submittedAt,
  });

  final String uid;
  final String fullName;
  final String phone;
  final String applicationId;
  final String? policePermissionLetterUrl;
  final ApplicationStatus status;
  final DateTime? submittedAt;

  factory HelperApplicationModel.fromMap(
      String uid, Map<String, dynamic> map) {
    return HelperApplicationModel(
      uid: uid,
      fullName: map['fullName'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      applicationId: map['applicationId'] as String? ?? '',
      policePermissionLetterUrl: map['policePermissionLetterUrl'] as String?,
      status: ApplicationStatus.fromString(map['status'] as String?),
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'phone': phone,
        'applicationId': applicationId,
        'policePermissionLetterUrl': policePermissionLetterUrl,
        'status': status.value,
        'submittedAt': FieldValue.serverTimestamp(),
      };
}
