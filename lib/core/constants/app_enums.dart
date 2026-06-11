/// App-wide enums. Each enum serializes to/from the exact string stored
/// in Firestore, keeping the database schema stable and type-safe in Dart.
library;

enum UserRole {
  citizen,
  helper,
  admin;

  String get value => name;

  static UserRole fromString(String? value) {
    return UserRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserRole.citizen,
    );
  }
}

enum VerificationStatus {
  notSubmitted('not_submitted'),
  pending('pending'),
  verified('verified'),
  rejected('rejected');

  const VerificationStatus(this.value);
  final String value;

  static VerificationStatus fromString(String? value) {
    return VerificationStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => VerificationStatus.notSubmitted,
    );
  }
}

enum SosStatus {
  active('active'),
  responding('responding'),
  resolved('resolved'),
  cancelled('cancelled');

  const SosStatus(this.value);
  final String value;

  static SosStatus fromString(String? value) {
    return SosStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SosStatus.active,
    );
  }
}

enum ReportStatus {
  inReview('in_review'),
  received('received'),
  underInvestigation('under_investigation'),
  assignedToOfficer('assigned_to_officer'),
  closed('closed');

  const ReportStatus(this.value);
  final String value;

  String get label {
    switch (this) {
      case ReportStatus.inReview:
        return 'In Review';
      case ReportStatus.received:
        return 'Report Received';
      case ReportStatus.underInvestigation:
        return 'Under Investigation';
      case ReportStatus.assignedToOfficer:
        return 'Assigned to Officer';
      case ReportStatus.closed:
        return 'Case Closed';
    }
  }

  static ReportStatus fromString(String? value) {
    return ReportStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ReportStatus.inReview,
    );
  }
}

enum ApplicationStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const ApplicationStatus(this.value);
  final String value;

  static ApplicationStatus fromString(String? value) {
    return ApplicationStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ApplicationStatus.pending,
    );
  }
}

enum UserType {
  guest('guest'),
  registered('registered');

  const UserType(this.value);
  final String value;

  static UserType fromString(String? value) {
    return UserType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => UserType.guest,
    );
  }
}
