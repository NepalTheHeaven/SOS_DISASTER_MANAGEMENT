import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_model.dart';
import 'repository_providers.dart';

/// Streams raw FirebaseAuth state; the router/splash listens to this to
/// decide which screen to show.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Convenience: the current uid, or null if signed out.
final currentUidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.uid;
});

/// True when the signed-in user is anonymous (guest mode).
final isGuestProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.isAnonymous ?? false;
});

/// Live profile of the signed-in user (null while loading or signed out).
final currentUserProfileProvider = StreamProvider<UserModel?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// Handles login / signup / guest / signout and exposes a loading+error state
/// the UI can bind buttons and snackbars to.
class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncData(null));
  final Ref _ref;

  Future<bool> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      await _ref.read(authRepositoryProvider).login(email, password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await _ref.read(authRepositoryProvider).signUp(
            fullName: fullName,
            phone: phone,
            email: email,
            password: password,
          );
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> continueAsGuest() async {
    state = const AsyncLoading();
    try {
      await _ref.read(authRepositoryProvider).continueAsGuest();
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<void> signOut() => _ref.read(authRepositoryProvider).signOut();
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>(
  (ref) => AuthController(ref),
);
