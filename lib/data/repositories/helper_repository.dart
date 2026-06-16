import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/firestore_paths.dart';
import '../../core/errors/failures.dart';
import '../models/geo_location.dart';
import '../models/helper_application_model.dart';
import '../models/helper_model.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

/// Nearby helper list/filter (Module 11 - map view excluded) and the
/// helper application flow (Module 12).
class HelperRepository {
  HelperRepository({
    required FirebaseFirestore firestore,
    required StorageService storageService,
    required LocationService locationService,
  })  : _firestore = firestore,
        _storage = storageService,
        _location = locationService;

  final FirebaseFirestore _firestore;
  final StorageService _storage;
  final LocationService _location;

  CollectionReference<Map<String, dynamic>> get _helpers =>
      _firestore.collection(FirestorePaths.helpers);

  CollectionReference<Map<String, dynamic>> get _applications =>
      _firestore.collection(FirestorePaths.helperApplications);

  /// Fetches helpers, computes distance from [origin], applies filters,
  /// and returns the list sorted nearest-first.
  Future<List<HelperModel>> getNearbyHelpers({
    required GeoLocation origin,
    bool onlyAvailable = true,
    bool onlyPoliceVerified = false,
    double radiusKm = 10,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _helpers;
      if (onlyAvailable) {
        query = query.where('isAvailable', isEqualTo: true);
      }
      if (onlyPoliceVerified) {
        query = query.where('isPoliceVerified', isEqualTo: true);
      }

      final snap = await query.get();
      final helpers = snap.docs
          .map((d) => HelperModel.fromMap(d.id, d.data()))
          .map((h) => h.copyWith(
                distanceKm: _location.distanceKm(origin, h.location),
              ))
          .where((h) => (h.distanceKm ?? double.infinity) <= radiusKm)
          .toList()
        ..sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));

      return helpers;
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Failed to load helpers.', e.code);
    }
  }

  Future<HelperModel?> getHelper(String helperId) async {
    final snap = await _helpers.doc(helperId).get();
    if (!snap.exists) return null;
    return HelperModel.fromMap(helperId, snap.data()!);
  }

  // ---- Helper application flow (Module 12) ----

  Future<String> submitApplication({
    required String uid,
    required String fullName,
    required String phone,
    required File policePermissionLetter,
  }) async {
    try {
      final applicationId = _generateApplicationId();
      final path =
          '${StoragePaths.helperDocs(uid)}/police_permission_letter.jpg';
      final url = await _storage.uploadFile(policePermissionLetter, path);

      final model = HelperApplicationModel(
        uid: uid,
        fullName: fullName,
        phone: phone,
        applicationId: applicationId,
        policePermissionLetterUrl: url,
        status: ApplicationStatus.pending,
      );

      await _applications.doc(uid).set(model.toMap());
      return applicationId;
    } on FirebaseException catch (e) {
      throw FirestoreException(
          e.message ?? 'Failed to submit application.', e.code);
    }
  }

  Stream<List<HelperApplicationModel>> watchApplications(
      ApplicationStatus status) {
    return _applications
        .where('status', isEqualTo: status.value)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => HelperApplicationModel.fromMap(d.id, d.data()))
            .toList());
  }

  /// Admin approves an application: updates status, promotes role, and
  /// creates the helpers/{uid} document so the user appears in Nearby Helpers.
  Future<void> approveApplication(HelperApplicationModel app) async {
    final batch = _firestore.batch();

    batch.update(
      _applications.doc(app.uid),
      {'status': ApplicationStatus.approved.value},
    );

    batch.update(
      _firestore.collection(FirestorePaths.users).doc(app.uid),
      {'role': UserRole.helper.value},
    );

    GeoLocation fallback = const GeoLocation(latitude: 0, longitude: 0);
    try {
      fallback = await _location.getCurrentLocation();
    } catch (_) {}

    final helperData = HelperModel(
      helperId: app.uid,
      userId: app.uid,
      name: app.fullName,
      phone: app.phone,
      location: fallback,
      isAvailable: true,
      isPoliceVerified: true,
    ).toMap();

    batch.set(_helpers.doc(app.uid), helperData);

    await batch.commit();
  }

  Future<void> rejectApplication(String uid) {
    return _applications
        .doc(uid)
        .update({'status': ApplicationStatus.rejected.value});
  }

  String _generateApplicationId() {
    final now = DateTime.now();
    final seq = (now.millisecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    return 'HLP-${now.year}-$seq';
  }
}
