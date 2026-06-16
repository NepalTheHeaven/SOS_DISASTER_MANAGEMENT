import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../data/models/helper_application_model.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/repository_providers.dart';

/// Screen 24 — Admin Helper Approval. Three tabs by status; admin can
/// approve (promotes user to helper) or reject pending applications.
class AdminHelperApprovalScreen extends ConsumerWidget {
  const AdminHelperApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Helper Approvals'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Approved'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              _ApplicationList(status: ApplicationStatus.pending),
              _ApplicationList(status: ApplicationStatus.approved),
              _ApplicationList(status: ApplicationStatus.rejected),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicationList extends ConsumerWidget {
  const _ApplicationList({required this.status});
  final ApplicationStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(helperApplicationsProvider(status));

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (apps) {
        if (apps.isEmpty) {
          return const Center(child: Text('No applications here.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: apps.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _ApplicationCard(app: apps[i]),
        );
      },
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  const _ApplicationCard({required this.app});
  final HelperApplicationModel app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(helperRepositoryProvider);
    final isPending = app.status == ApplicationStatus.pending;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person_outline)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.fullName,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      Text('ID: ${app.applicationId}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (app.policePermissionLetterUrl != null)
                  TextButton(
                    onPressed: () => launchUrl(
                      Uri.parse(app.policePermissionLetterUrl!),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: const Text('View'),
                  ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await repo.rejectApplication(app.uid);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Application rejected.')),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await repo.approveApplication(app);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Helper approved.')),
                          );
                        }
                      },
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
