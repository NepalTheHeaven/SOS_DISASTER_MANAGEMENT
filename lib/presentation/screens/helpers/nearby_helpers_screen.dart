import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routing/routes.dart';
import '../../../providers/helper_provider.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/helper_card.dart';
import '../../widgets/primary_button.dart';

/// Screen 11 — Nearby Helpers (list). Filters by availability + police
/// verification, sorted nearest-first. The map view (screen 10) is omitted
/// because it requires a Google Maps API key.
class NearbyHelpersScreen extends ConsumerWidget {
  const NearbyHelpersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final helpersAsync = ref.watch(nearbyHelpersProvider);
    final filter = ref.watch(helperFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Helpers'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(18),
          child: Text('Available to help you',
              style:
                  TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: !filter.onlyPoliceVerified,
                    onSelected: (_) => ref
                        .read(helperFilterProvider.notifier)
                        .state = filter.copyWith(onlyPoliceVerified: false),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Police Verified'),
                    selected: filter.onlyPoliceVerified,
                    onSelected: (_) => ref
                        .read(helperFilterProvider.notifier)
                        .state = filter.copyWith(onlyPoliceVerified: true),
                  ),
                ],
              ),
            ),
            Expanded(
              child: helpersAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                    child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('$e', textAlign: TextAlign.center),
                )),
                data: (helpers) {
                  if (helpers.isEmpty) {
                    return const Center(
                        child: Text('No helpers found nearby.'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: helpers.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final h = helpers[i];
                      return HelperCard(
                        helper: h,
                        onTap: () => Navigator.of(context)
                            .pushNamed(Routes.helperProfile, arguments: h.helperId),
                        trailing: IconButton(
                          icon: const Icon(Icons.call,
                              color: AppColors.primary),
                          onPressed: () => ref
                              .read(emergencyDirectoryRepositoryProvider)
                              .dial(h.phone),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: PrimaryButton(
                label: 'Select Helpers',
                onPressed: () => Navigator.of(context)
                    .pushNamed(Routes.selectHelpers),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
