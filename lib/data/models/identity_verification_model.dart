import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';

/// Maps to: identityVerifications/{uid}  (Module 6 - Identity Verification)
class IdentityVerificationModel {
  const IdentityVerificationModel({
    required this.uid,
    this.nidFrontUrl,
    this.nidBackUrl,
    this.selfieUrl,
    this.status = VerificationStatus.pending,
    this.submittedAt,
  });

  final String uid;
  final String? nidFrontUrl;
  final String? nidBackUrl;
  final String? selfieUrl;
  final VerificationStatus status;
  final DateTime? submittedAt;

  bool get isComplete =>
      nidFrontUrl != null && nidBackUrl != null && selfieUrl != null;

  factory IdentityVerificationModel.fromMap(
      String uid, Map<String, dynamic> map) {
    return IdentityVerificationModel(
      uid: uid,
      nidFrontUrl: map['nidFrontUrl'] as String?,
      nidBackUrl: map['nidBackUrl'] as String?,
      selfieUrl: map['selfieUrl'] as String?,
      status: VerificationStatus.fromString(map['status'] as String?),
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'nidFrontUrl': nidFrontUrl,
        'nidBackUrl': nidBackUrl,
        'selfieUrl': selfieUrl,
        'status': status.value,
        'submittedAt': FieldValue.serverTimestamp(),
      };
}
