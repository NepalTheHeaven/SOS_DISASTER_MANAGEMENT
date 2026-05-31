import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_enums.dart';
import '../data/models/helper_application_model.dart';
import 'repository_providers.dart';

/// Helper applications filtered by status — powers the admin approval tabs.
final helperApplicationsProvider = StreamProvider.family<
    List<HelperApplicationModel>, ApplicationStatus>((ref, status) {
  return ref.watch(helperRepositoryProvider).watchApplications(status);
});
