import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../models/identity_verification_model.dart';
import '../services/storage_service.dart';

/// Identity verification (Module 6). Uploads NID front/back + selfie to
/// Storage and tracks status in identityVerifications/{uid}. Admin later
/// flips the status to verified/rejected.
class VerificationRepository {
  VerificationRepository({
    required FirebaseFirestore firestore,
    required StorageService storageService,
  })  : _firestore = firestore,
        _storage = storageService;

  final FirebaseFirestore _firestore;
  final StorageService _storage;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestorePaths.identityVerifications);

  Future<void> submitVerification({
    required String uid,
    required File nidFront,
    required File nidBack,
    required File selfie,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final base = StoragePaths.identity(uid);

      // Sequential uploads, reporting combined progress across three files.
      final frontUrl = await _storage.uploadFile(
        nidFront,
        '$base/nid_front.jpg',
        onProgress: (p) => onProgress?.call(p / 3),
      );
      final backUrl = await _storage.uploadFile(
        nidBack,
        '$base/nid_back.jpg',
        onProgress: (p) => onProgress?.call((1 + p) / 3),
      );
      final selfieUrl = await _storage.uploadFile(
        selfie,
        '$base/selfie.jpg',
        onProgress: (p) => onProgress?.call((2 + p) / 3),
      );

      final model = IdentityVerificationModel(
        uid: uid,
        nidFrontUrl: frontUrl,
        nidBackUrl: backUrl,
        selfieUrl: selfieUrl,
        status: VerificationStatus.pending,
      );

      await _col.doc(uid).set(model.toMap());

      // Reflect pending state on the user profile too.
      await _firestore
          .collection(FirestorePaths.users)
          .doc(uid)
          .update({'verificationStatus': VerificationStatus.pending.value});
    } on FirebaseException catch (e) {
      throw FirestoreException(
          e.message ?? 'Failed to submit verification.', e.code);
    }
  }

  Stream<IdentityVerificationModel?> watchVerification(String uid) {
    return _col.doc(uid).snapshots().map(
          (snap) => snap.exists
              ? IdentityVerificationModel.fromMap(uid, snap.data()!)
              : null,
        );
  }

  /// Admin action.
  Future<void> setStatus(String uid, VerificationStatus status) async {
    await _col.doc(uid).update({'status': status.value});
    await _firestore.collection(FirestorePaths.users).doc(uid).update({
      'verificationStatus': status.value,
      'isVerified': status == VerificationStatus.verified,
    });
  }
}
