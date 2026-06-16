import 'package:flutter/material.dart';

import '../../presentation/screens/admin/admin_dashboard_screen.dart';
import '../../presentation/screens/admin/admin_helper_approval_screen.dart';
import '../../presentation/screens/cases/case_details_screen.dart';
import '../../presentation/screens/cases/evidence_upload_screen.dart';
import '../../presentation/screens/cases/my_cases_screen.dart';
import '../../presentation/screens/cases/report_incident_screen.dart';
import '../../presentation/screens/helpers/helper_application_screen.dart';
import '../../presentation/screens/helpers/helper_incoming_sos_screen.dart';
import '../../presentation/screens/helpers/helper_profile_screen.dart';
import '../../presentation/screens/helpers/nearby_helpers_screen.dart';
import '../../presentation/screens/helpers/select_helpers_screen.dart';
import '../../presentation/screens/home/department_call_screen.dart';
import '../../presentation/screens/home/home_shell.dart';
import '../../presentation/screens/onboarding/emergency_directory_screen.dart';
import '../../presentation/screens/onboarding/guest_sos_screen.dart';
import '../../presentation/screens/onboarding/identity_verification_screen.dart';
import '../../presentation/screens/onboarding/login_screen.dart';
import '../../presentation/screens/onboarding/role_selection_screen.dart';
import '../../presentation/screens/onboarding/signup_screen.dart';
import '../../presentation/screens/onboarding/splash_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/sos/sos_calling_screen.dart';
import 'routes.dart';

/// Central route table. Screens needing arguments read them from
/// [RouteSettings.arguments] here so call sites stay simple.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case Routes.splash:
        page = const SplashScreen();
      case Routes.roleSelection:
        page = const RoleSelectionScreen();
      case Routes.guestSos:
        page = const GuestSosScreen();
      case Routes.login:
        page = const LoginScreen();
      case Routes.signup:
        page = const SignupScreen();
      case Routes.identityVerification:
        page = const IdentityVerificationScreen();
      case Routes.home:
        page = const HomeShell();
      case Routes.sosCalling:
        page = const SosCallingScreen();
      case Routes.nearbyHelpers:
        page = const NearbyHelpersScreen();
      case Routes.selectHelpers:
        page = const SelectHelpersScreen();
      case Routes.emergencyDirectory:
        page = const EmergencyDirectoryScreen();
      case Routes.myCases:
        page = const MyCasesScreen();
      case Routes.reportIncident:
        page = const ReportIncidentScreen();
      case Routes.caseDetails:
        page = CaseDetailsScreen(reportId: settings.arguments as String);
      case Routes.profile:
        page = const ProfileScreen();
      case Routes.helperApplication:
        page = const HelperApplicationScreen();
      case Routes.helperProfile:
        page = HelperProfileScreen(helperId: settings.arguments as String);
      case Routes.adminDashboard:
        page = const AdminDashboardScreen();
      case Routes.adminHelperApproval:
        page = const AdminHelperApprovalScreen();
      case Routes.helperIncomingSos:
        page = const HelperIncomingSosScreen();
      case Routes.departmentCall:
        final args = settings.arguments as Map<String, String>;
        page = DepartmentCallScreen(
          department: args['department'] ?? '',
          number: args['number'] ?? '',
        );
      case Routes.evidenceUpload:
        page = EvidenceUploadScreen(reportId: settings.arguments as String);
      default:
        page = const _UnknownRoute();
    }
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}

class _UnknownRoute extends StatelessWidget {
  const _UnknownRoute();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Page not found')),
    );
  }
}
