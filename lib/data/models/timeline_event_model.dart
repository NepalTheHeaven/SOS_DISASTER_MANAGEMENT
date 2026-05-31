import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';

/// Maps to: reports/{reportId}/timeline/{eventId}  (Module 10 - Case Timeline)
class TimelineEventModel {
  const TimelineEventModel({
    required this.eventId,
    required this.status,
    required this.message,
    this.updatedBy,
    this.createdAt,
  });

  final String eventId;
  final ReportStatus status;
  final String message;
  final String? updatedBy;
  final DateTime? createdAt;

  factory TimelineEventModel.fromMap(String eventId, Map<String, dynamic> map) {
    return TimelineEventModel(
      eventId: eventId,
      status: ReportStatus.fromString(map['status'] as String?),
      message: map['message'] as String? ?? '',
      updatedBy: map['updatedBy'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'status': status.value,
        'message': message,
        'updatedBy': updatedBy,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
