import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../models/emergency_number_model.dart';

/// Reads emergencyNumbers/{cityId} and launches phone dials (Module 4).
class EmergencyDirectoryRepository {
  EmergencyDirectoryRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(FirestorePaths.emergencyNumbers);

  Future<EmergencyDirectoryModel?> getForCity(String cityId) async {
    try {
      final snap = await _col.doc(cityId).get();
      if (!snap.exists) return null;
      return EmergencyDirectoryModel.fromMap(cityId, snap.data()!);
    } on FirebaseException catch (e) {
      throw FirestoreException(
          e.message ?? 'Failed to load directory.', e.code);
    }
  }

  Stream<EmergencyDirectoryModel?> watchForCity(String cityId) {
    return _col.doc(cityId).snapshots().map(
          (snap) => snap.exists
              ? EmergencyDirectoryModel.fromMap(cityId, snap.data()!)
              : null,
        );
  }

  /// Opens the phone dialer with the given number (tel: URI).
  Future<void> dial(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (!await launchUrl(uri)) {
      throw AppException('Could not place call to $number');
    }
  }
}
