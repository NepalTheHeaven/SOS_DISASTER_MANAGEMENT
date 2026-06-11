import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routing/routes.dart';
import '../../../data/models/report_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/status_chip.dart';

/// My Cases — the user's submitted reports. Embeddable in the home shell
/// (no app bar) or standalone (with app bar).
class MyCasesScreen extends ConsumerWidget {
  const MyCasesScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);

    final body = uid == null
        ? const Center(child: Text('Sign in to view your cases.'))
        : StreamBuilder<List<ReportModel>>(
            stream: ref.watch(reportRepositoryProvider).watchUserReports(uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final reports = snapshot.data!;
              if (reports.isEmpty) {
                return const Center(child: Text('No cases yet.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: reports.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final r = reports[i];
                  return Card(
                    child: ListTile(
                      title: Text(r.incidentType,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(r.caseId ?? r.reportId),
                      trailing: StatusChip(
                          label: r.status.label,
                          color: AppColors.statusInReview),
                      onTap: () => Navigator.of(context).pushNamed(
                          Routes.caseDetails,
                          arguments: r.reportId),
                    ),
                  );
                },
              );
            },
          );

    if (embedded) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('My Cases')),
      body: SafeArea(child: body),
    );
  }
}
