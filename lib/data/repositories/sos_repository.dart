import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../models/geo_location.dart';
import '../models/sos_request_model.dart';

/// Manages sosRequests/{sosId} (Module 3 - Guest & registered SOS).
class SosRepository {
  SosRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestorePaths.sosRequests);

  /// Raises an SOS. Works for both guests (anonymous) and registered users.
  Future<String> raiseSos({
    required String emergencyType,
    required GeoLocation location,
    required UserType userType,
    String? userId,
    String displayName = 'Unknown User',
  }) async {
    try {
      final model = SosRequestModel(
        sosId: '',
        userType: userType,
        displayName: displayName,
        emergencyType: emergencyType,
        location: location,
        userId: userId,
        status: SosStatus.active,
      );
      final ref = await _col.add(model.toMap());
      return ref.id;
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Failed to send SOS.', e.code);
    }
  }

  Future<void> updateStatus(String sosId, SosStatus status) async {
    try {
      await _col.doc(sosId).update({'status': status.value});
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Failed to update SOS.', e.code);
    }
  }

  /// Live feed of active requests for the admin dashboard.
  Stream<List<SosRequestModel>> watchActive() {
    return _col
        .where('status', isEqualTo: SosStatus.active.value)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SosRequestModel.fromMap(d.id, d.data()))
            .toList());
  }
}
