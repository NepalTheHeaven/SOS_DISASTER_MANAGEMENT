import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/routing/routes.dart';
import '../../../data/models/report_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/status_chip.dart';

/// Screen 8 — Home Dashboard (logged in). Greeting, location, big SOS,
/// quick-action grid, and recent activity from the user's reports.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  Future<void> _raiseSos(BuildContext context, WidgetRef ref) async {
    try {
      final location =
          await ref.read(locationServiceProvider).getCurrentLocation();
      final profile = ref.read(currentUserProfileProvider).valueOrNull;
      await ref.read(sosRepositoryProvider).raiseSos(
            emergencyType: 'General',
            location: location,
            userType: UserType.registered,
            userId: profile?.uid,
            displayName: profile?.fullName ?? 'User',
          );
      if (context.mounted) {
        Navigator.of(context).pushNamed(Routes.sosCalling);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final uid = ref.watch(currentUidProvider);
    final Stream<List<ReportModel>> reports = uid == null
        ? Stream.value(const [])
        : ref.watch(reportRepositoryProvider).watchUserReports(uid);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                  radius: 22, child: Icon(Icons.person_outline)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hello, ${profile?.fullName.split(' ').first ?? 'there'} ',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  if (profile?.isVerified ?? false)
                    const VerifiedBadge(label: 'Verified Citizen'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_on_outlined,
                    color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Sharing your live location',
                      style: TextStyle(fontWeight: FontWeight.w500)),
                ),
                StatusChip(label: 'Live', color: AppColors.success),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onLongPress: () => _raiseSos(context, ref),
            child: Container(
            height: 400,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Emergency SOS',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      Text('Press & Hold',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    child: const Center(
                      child: Text('SOS',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.6,
            children: [
              _QuickAction(
                  icon: Icons.report_outlined,
                  label: 'Report Incident',
                  onTap: () => Navigator.of(context)
                      .pushNamed(Routes.reportIncident)),
              _QuickAction(
                  icon: Icons.people_outline,
                  label: 'Nearby Helpers',
                  onTap: () => Navigator.of(context)
                      .pushNamed(Routes.nearbyHelpers)),
              _QuickAction(
                  icon: Icons.menu_book_outlined,
                  label: 'Emergency Directory',
                  onTap: () => Navigator.of(context)
                      .pushNamed(Routes.emergencyDirectory)),
              _QuickAction(
                  icon: Icons.folder_outlined,
                  label: 'My Cases',
                  onTap: () =>
                      Navigator.of(context).pushNamed(Routes.myCases)),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Recent Activity',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          StreamBuilder<List<ReportModel>>(
            stream: reports,
            builder: (context, snapshot) {
              final list = snapshot.data ?? const [];
              if (list.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No recent activity.',
                      style: TextStyle(color: AppColors.textSecondary)),
                );
              }
              return Column(
                children: list.take(3).map((r) {
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber_outlined,
                          color: AppColors.primary),
                      title: Text(r.incidentType),
                      subtitle: Text('Case ID: ${r.caseId ?? r.reportId}'),
                      trailing: StatusChip(
                          label: r.status.label,
                          color: AppColors.statusInReview),
                      onTap: () => Navigator.of(context).pushNamed(
                          Routes.caseDetails,
                          arguments: r.reportId),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      ),
    );
  }
}
