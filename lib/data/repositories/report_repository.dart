import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../models/evidence_model.dart';
import '../models/geo_location.dart';
import '../models/report_model.dart';
import '../models/timeline_event_model.dart';
import '../services/hash_service.dart';
import '../services/storage_service.dart';

/// The heart of case management. Combines:
///  - Module 7  Incident Report
///  - Module 8  Evidence Upload
///  - Module 9  SHA-256 Hash
///  - Module 10 Case Timeline
class ReportRepository {
  ReportRepository({
    required FirebaseFirestore firestore,
    required StorageService storageService,
    required HashService hashService,
  })  : _firestore = firestore,
        _storage = storageService,
        _hash = hashService;

  final FirebaseFirestore _firestore;
  final StorageService _storage;
  final HashService _hash;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestorePaths.reports);

  /// Creates a report document and seeds its first timeline event.
  Future<String> createReport({
    required String userId,
    required String userName,
    required String incidentType,
    required String description,
    required GeoLocation location,
  }) async {
    try {
      final caseId = _generateCaseId();
      final model = ReportModel(
        reportId: '',
        userId: userId,
        userName: userName,
        incidentType: incidentType,
        description: description,
        location: location,
        status: ReportStatus.inReview,
        caseId: caseId,
      );

      final ref = await _col.add(model.toMap());
      await addTimelineEvent(
        ref.id,
        status: ReportStatus.inReview,
        message: 'Report submitted',
      );
      return ref.id;
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Failed to submit report.', e.code);
    }
  }

  /// Hashes the file locally, uploads it, then appends the evidence record.
  /// Returns the completed [EvidenceModel] (URL + SHA-256).
  Future<EvidenceModel> uploadEvidence({
    required String reportId,
    required File file,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final hash = await _hash.hashFile(file);
    final path = '${StoragePaths.evidence(reportId)}/$fileName';
    final url = await _storage.uploadFile(file, path, onProgress: onProgress);

    final evidence = EvidenceModel(
      fileUrl: url,
      sha256Hash: hash,
      fileName: fileName,
      timestamp: DateTime.now(),
    );

    await _col.doc(reportId).update({
      'evidence': FieldValue.arrayUnion([evidence.toMap()]),
    });

    return evidence;
  }

  Future<void> addTimelineEvent(
    String reportId, {
    required ReportStatus status,
    required String message,
    String? updatedBy,
  }) async {
    final event = TimelineEventModel(
      eventId: '',
      status: status,
      message: message,
      updatedBy: updatedBy,
    );
    await _firestore
        .collection(FirestorePaths.reportTimeline(reportId))
        .add(event.toMap());
  }

  /// Admin status change: updates the report and records a timeline entry.
  Future<void> updateStatus(
    String reportId, {
    required ReportStatus status,
    String? assignedOfficer,
    String? updatedBy,
  }) async {
    final fields = <String, dynamic>{'status': status.value};
    if (assignedOfficer != null) fields['assignedOfficer'] = assignedOfficer;

    await _col.doc(reportId).update(fields);
    await addTimelineEvent(
      reportId,
      status: status,
      message: status.label,
      updatedBy: updatedBy,
    );
  }

  Stream<List<ReportModel>> watchUserReports(String userId) {
    return _col
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ReportModel.fromMap(d.id, d.data())).toList());
  }

  Stream<ReportModel?> watchReport(String reportId) {
    return _col.doc(reportId).snapshots().map(
          (snap) =>
              snap.exists ? ReportModel.fromMap(snap.id, snap.data()!) : null,
        );
  }

  Stream<List<TimelineEventModel>> watchTimeline(String reportId) {
    return _firestore
        .collection(FirestorePaths.reportTimeline(reportId))
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TimelineEventModel.fromMap(d.id, d.data()))
            .toList());
  }

  /// Admin feed of every report, newest first.
  Stream<List<ReportModel>> watchAllReports() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
        (snap) =>
            snap.docs.map((d) => ReportModel.fromMap(d.id, d.data())).toList());
  }

  String _generateCaseId() {
    final now = DateTime.now();
    final seq = (now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0');
    return 'SG-${now.year}-$seq';
  }
}
