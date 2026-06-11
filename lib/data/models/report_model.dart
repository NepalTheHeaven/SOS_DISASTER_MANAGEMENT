import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';
import 'evidence_model.dart';
import 'geo_location.dart';

/// Maps to: reports/{reportId}  (Module 7 - Incident Report Service)
class ReportModel {
  const ReportModel({
    required this.reportId,
    required this.userId,
    required this.userName,
    required this.incidentType,
    required this.description,
    required this.location,
    this.status = ReportStatus.inReview,
    this.evidence = const [],
    this.assignedOfficer,
    this.caseId,
    this.createdAt,
  });

  final String reportId;
  final String userId;
  final String userName;
  final String incidentType;
  final String description;
  final GeoLocation location;
  final ReportStatus status;
  final List<EvidenceModel> evidence;
  final String? assignedOfficer;
  final String? caseId;
  final DateTime? createdAt;

  List<String> get evidenceUrls => evidence.map((e) => e.fileUrl).toList();

  factory ReportModel.fromMap(String reportId, Map<String, dynamic> map) {
    final rawEvidence = (map['evidence'] as List<dynamic>?) ?? const [];
    return ReportModel(
      reportId: reportId,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? 'Unknown',
      incidentType: map['incidentType'] as String? ?? '',
      description: map['description'] as String? ?? '',
      location: GeoLocation.fromMap(
          (map['location'] as Map<String, dynamic>?) ?? const {}),
      status: ReportStatus.fromString(map['status'] as String?),
      evidence: rawEvidence
          .map((e) => EvidenceModel.fromMap(e as Map<String, dynamic>))
          .toList(),
      assignedOfficer: map['assignedOfficer'] as String?,
      caseId: map['caseId'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'incidentType': incidentType,
        'description': description,
        'location': location.toMap(),
        'status': status.value,
        'evidence': evidence.map((e) => e.toMap()).toList(),
        'assignedOfficer': assignedOfficer,
        'caseId': caseId,
        'createdAt': FieldValue.serverTimestamp(),
      };

  ReportModel copyWith({
    ReportStatus? status,
    List<EvidenceModel>? evidence,
    String? assignedOfficer,
  }) {
    return ReportModel(
      reportId: reportId,
      userId: userId,
      userName: userName,
      incidentType: incidentType,
      description: description,
      location: location,
      status: status ?? this.status,
      evidence: evidence ?? this.evidence,
      assignedOfficer: assignedOfficer ?? this.assignedOfficer,
      caseId: caseId,
      createdAt: createdAt,
    );
  }
}
