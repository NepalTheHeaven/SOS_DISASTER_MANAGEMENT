import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/emergency_number_model.dart';
import 'repository_providers.dart';

/// Default city document to read the directory from. In production this would
/// be resolved from the user's detected location.
const kDefaultCityId = 'pokhara';

/// Live emergency directory for the given city.
final emergencyDirectoryProvider =
    StreamProvider.family<EmergencyDirectoryModel?, String>((ref, cityId) {
  return ref
      .watch(emergencyDirectoryRepositoryProvider)
      .watchForCity(cityId);
});
