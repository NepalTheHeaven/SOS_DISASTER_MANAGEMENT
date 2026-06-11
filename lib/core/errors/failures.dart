/// Low-level exceptions thrown by the services layer (Firebase wrappers).
/// Repositories catch these and convert them into [Failure]s.
class AppException implements Exception {
  const AppException(this.message, [this.code]);
  final String message;
  final String? code;

  @override
  String toString() => 'AppException($code): $message';
}

class AuthException extends AppException {
  const AuthException(super.message, [super.code]);
}

class FirestoreException extends AppException {
  const FirestoreException(super.message, [super.code]);
}

class StorageException extends AppException {
  const StorageException(super.message, [super.code]);
}

class LocationException extends AppException {
  const LocationException(super.message, [super.code]);
}

/// User-facing failures surfaced to the UI layer. Always carry a clean,
/// human-readable [message] safe to show in a SnackBar or dialog.
class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}
