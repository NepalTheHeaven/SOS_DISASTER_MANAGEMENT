import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/emergency_directory_repository.dart';
import '../data/repositories/helper_repository.dart';
import '../data/repositories/report_repository.dart';
import '../data/repositories/sos_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/verification_repository.dart';
import '../data/services/auth_service.dart';
import '../data/services/hash_service.dart';
import '../data/services/location_service.dart';
import '../data/services/storage_service.dart';

/// Single file that builds the entire dependency graph with Riverpod.
/// Anything in the app can read a repository via `ref.read(xRepositoryProvider)`
/// without knowing how Firebase is constructed underneath.

// ---- Firebase SDK singletons ----
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
final firebaseStorageProvider = Provider<FirebaseStorage>(
  (ref) => FirebaseStorage.instance,
);

// ---- Services ----
final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(firebaseAuthProvider)),
);
final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(ref.watch(firebaseStorageProvider)),
);
final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);
final hashServiceProvider = Provider<HashService>(
  (ref) => const HashService(),
);

// ---- Repositories ----
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    authService: ref.watch(authServiceProvider),
    firestore: ref.watch(firestoreProvider),
  ),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider)),
);

final sosRepositoryProvider = Provider<SosRepository>(
  (ref) => SosRepository(ref.watch(firestoreProvider)),
);

final emergencyDirectoryRepositoryProvider =
    Provider<EmergencyDirectoryRepository>(
  (ref) => EmergencyDirectoryRepository(ref.watch(firestoreProvider)),
);

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(
    firestore: ref.watch(firestoreProvider),
    storageService: ref.watch(storageServiceProvider),
    hashService: ref.watch(hashServiceProvider),
  ),
);

final helperRepositoryProvider = Provider<HelperRepository>(
  (ref) => HelperRepository(
    firestore: ref.watch(firestoreProvider),
    storageService: ref.watch(storageServiceProvider),
    locationService: ref.watch(locationServiceProvider),
  ),
);

final verificationRepositoryProvider = Provider<VerificationRepository>(
  (ref) => VerificationRepository(
    firestore: ref.watch(firestoreProvider),
    storageService: ref.watch(storageServiceProvider),
  ),
);
