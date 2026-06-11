import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/routing/routes.dart';
import '../../../data/models/report_model.dart';
import '../../../providers/admin_provider.dart';

/// Screen 27 — Admin Dashboard (dark theme). Live analytics counts derived
/// from all reports, plus a recent-reports feed. Tapping a report opens the
/// shared case details screen; "Helpers" opens the approval queue.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(allReportsProvider);

    return Scaffold(
      backgroundColor: AppColors.adminBackground,
      appBar: AppBar(
        backgroundColor: AppColors.adminBackground,
        foregroundColor: Colors.white,
        title: const Text('Admin Dashboard',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
              onPressed: () => Navigator.of(context)
                  .pushNamed(Routes.adminHelperApproval),
              icon: const Icon(Icons.verified_user_outlined)),
        ],
      ),
      body: SafeArea(
        child: reportsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              Center(child: Text('$e', style: const TextStyle(color: Colors.white))),
          data: (reports) {
            final total = reports.length;
            final active = reports
                .where((r) => r.status != ReportStatus.closed)
                .length;
            final underReview = reports
                .where((r) =>
                    r.status == ReportStatus.inReview ||
                    r.status == ReportStatus.underInvestigation)
                .length;
            final resolved = reports
                .where((r) => r.status == ReportStatus.closed)
                .length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    _StatCard(label: 'Total Reports', value: total),
                    const SizedBox(width: 10),
                    _StatCard(label: 'Active Cases', value: active),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _StatCard(label: 'Under Review', value: underReview),
                    const SizedBox(width: 10),
                    _StatCard(label: 'Resolved', value: resolved),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Recent Reports',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 12),
                if (reports.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('No reports yet.',
                        style: TextStyle(color: Colors.white54)),
                  )
                else
                  ...reports.take(10).map((r) => _ReportTile(report: r)),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.adminSurface,
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.white54,
        onTap: (i) {
          if (i == 2) {
            Navigator.of(context).pushNamed(Routes.adminHelperApproval);
          }
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.description_outlined), label: 'Reports'),
          BottomNavigationBarItem(
              icon: Icon(Icons.people_outline), label: 'Helpers'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.adminSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.report});
  final ReportModel report;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.adminSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Icon(Icons.warning_amber_outlined, color: Colors.white),
        ),
        title: Text(report.incidentType,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
        subtitle: Text(report.status.label,
            style: const TextStyle(color: Colors.white54)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: () => Navigator.of(context)
            .pushNamed(Routes.caseDetails, arguments: report.reportId),
      ),
    );
  }
}
