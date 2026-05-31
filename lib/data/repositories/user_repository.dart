import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../models/user_model.dart';

/// CRUD for users/{uid} (Module 2 - User Profile Service).
class UserRepository {
  UserRepository(this._firestore);
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection(FirestorePaths.users).doc(uid);

  /// One-shot read.
  Future<UserModel?> getUser(String uid) async {
    try {
      final snap = await _doc(uid).get();
      if (!snap.exists) return null;
      return UserModel.fromMap(uid, snap.data()!);
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Failed to load profile.', e.code);
    }
  }

  /// Live profile stream for the Home/Profile screens.
  Stream<UserModel?> watchUser(String uid) {
    return _doc(uid).snapshots().map(
          (snap) => snap.exists ? UserModel.fromMap(uid, snap.data()!) : null,
        );
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> fields) async {
    try {
      await _doc(uid).update(fields);
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Failed to update profile.', e.code);
    }
  }

  /// Saves the device FCM token (token capture is buildable; push delivery
  /// requires Cloud Functions and is intentionally out of scope here).
  Future<void> saveFcmToken(String uid, String token) {
    return updateProfile(uid, {'fcmToken': token});
  }
}
