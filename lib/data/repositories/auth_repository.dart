import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/firestore_paths.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Coordinates authentication (Module 1) with user-profile bootstrapping
/// (Module 2). After registration it creates the users/{uid} document.
class AuthRepository {
  AuthRepository({
    required AuthService authService,
    required FirebaseFirestore firestore,
  })  : _authService = authService,
        _firestore = firestore;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _authService.authStateChanges();
  User? get currentUser => _authService.currentUser;
  bool get isSignedIn => _authService.currentUser != null;
  bool get isGuest => _authService.currentUser?.isAnonymous ?? false;

  Future<User> login(String email, String password) {
    return _authService.signInWithEmail(email, password);
  }

  Future<User> continueAsGuest() {
    return _authService.signInAnonymously();
  }

  /// Registers the account and writes the initial profile document.
  Future<UserModel> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final user = await _authService.registerWithEmail(email, password);

    final model = UserModel(
      uid: user.uid,
      fullName: fullName,
      phone: phone,
      email: email,
      role: UserRole.citizen,
      verificationStatus: VerificationStatus.notSubmitted,
      isVerified: false,
    );

    await _firestore
        .collection(FirestorePaths.users)
        .doc(user.uid)
        .set(model.toMap());

    return model;
  }

  Future<void> sendPasswordReset(String email) {
    return _authService.sendPasswordReset(email);
  }

  Future<void> signOut() => _authService.signOut();
}
