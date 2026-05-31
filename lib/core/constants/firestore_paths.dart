/// Single source of truth for every Firestore collection and subcollection path.
/// Repositories reference these constants instead of hard-coding strings,
/// so a schema rename is a one-line change.
class FirestorePaths {
  FirestorePaths._();

  // Top-level collections
  static const String users = 'users';
  static const String sosRequests = 'sosRequests';
  static const String emergencyNumbers = 'emergencyNumbers';
  static const String reports = 'reports';
  static const String helpers = 'helpers';
  static const String helperApplications = 'helperApplications';
  static const String helperRequests = 'helperRequests';
  static const String identityVerifications = 'identityVerifications';

  // Subcollections
  static const String timeline = 'timeline';

  /// reports/{reportId}/timeline
  static String reportTimeline(String reportId) =>
      '$reports/$reportId/$timeline';
}

/// Cloud Storage folder paths.
class StoragePaths {
  StoragePaths._();

  static String evidence(String reportId) => 'evidence/$reportId';
  static String identity(String uid) => 'identity/$uid';
  static String helperDocs(String uid) => 'helperApplications/$uid';
}
