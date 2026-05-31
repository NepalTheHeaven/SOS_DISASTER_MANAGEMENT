import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/helper_model.dart';
import 'repository_providers.dart';

/// Filter state for the nearby-helpers list.
class HelperFilter {
  const HelperFilter({this.onlyPoliceVerified = false});
  final bool onlyPoliceVerified;

  HelperFilter copyWith({bool? onlyPoliceVerified}) =>
      HelperFilter(onlyPoliceVerified: onlyPoliceVerified ?? this.onlyPoliceVerified);
}

final helperFilterProvider =
    StateProvider<HelperFilter>((ref) => const HelperFilter());

/// Fetches nearby helpers from the user's current location, applying filters.
final nearbyHelpersProvider =
    FutureProvider<List<HelperModel>>((ref) async {
  final filter = ref.watch(helperFilterProvider);
  final location =
      await ref.read(locationServiceProvider).getCurrentLocation();
  return ref.read(helperRepositoryProvider).getNearbyHelpers(
        origin: location,
        onlyPoliceVerified: filter.onlyPoliceVerified,
      );
});
