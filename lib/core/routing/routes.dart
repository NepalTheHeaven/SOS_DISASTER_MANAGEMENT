/// Named routes for the whole app. Screens reference these constants
/// instead of raw strings.
class Routes {
  Routes._();

  // Onboarding & entry
  static const String splash = '/';
  static const String roleSelection = '/role-selection';
  static const String guestSos = '/guest-sos';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String identityVerification = '/identity-verification';

  // Home & SOS
  static const String home = '/home';
  static const String sosCalling = '/sos-calling';
  static const String nearbyHelpers = '/nearby-helpers';
  static const String selectHelpers = '/select-helpers';

  // Directory
  static const String emergencyDirectory = '/emergency-directory';

  // Cases
  static const String myCases = '/my-cases';
  static const String caseDetails = '/case-details';
  static const String reportIncident = '/report-incident';

  // Profile & helper
  static const String profile = '/profile';
  static const String helperApplication = '/helper-application';

  // Admin
  static const String adminDashboard = '/admin';
  static const String adminHelperApproval = '/admin/helper-approval';

  // Helper
  static const String helperProfile = '/helper-profile';
  static const String helperIncomingSos = '/helper-incoming-sos';

  // Department call
  static const String departmentCall = '/department-call';

  // Evidence
  static const String evidenceUpload = '/evidence-upload';
}
