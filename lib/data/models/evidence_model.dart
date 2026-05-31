import 'package:cloud_firestore/cloud_firestore.dart';

/// A single piece of uploaded evidence with its integrity hash.
/// Embedded inside ReportModel (Modules 8 - Upload, 9 - SHA-256 Hash).
class EvidenceModel {
  const EvidenceModel({
    required this.fileUrl,
    required this.sha256Hash,
    this.fileName,
    this.timestamp,
  });

  final String fileUrl;
  final String sha256Hash;
  final String? fileName;
  final DateTime? timestamp;

  /// Shortened hash for display, e.g. a7f32bc0efde001a2f51ed...
  String get shortHash =>
      sha256Hash.length > 22 ? '${sha256Hash.substring(0, 22)}...' : sha256Hash;

  factory EvidenceModel.fromMap(Map<String, dynamic> map) {
    return EvidenceModel(
      fileUrl: map['fileUrl'] as String? ?? '',
      sha256Hash: map['sha256Hash'] as String? ?? '',
      fileName: map['fileName'] as String?,
      timestamp: (map['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'fileUrl': fileUrl,
        'sha256Hash': sha256Hash,
        'fileName': fileName,
        'timestamp': timestamp != null
            ? Timestamp.fromDate(timestamp!)
            : FieldValue.serverTimestamp(),
      };
}
