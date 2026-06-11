import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/report_model.dart';
import '../../../data/models/timeline_event_model.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/status_chip.dart';

/// Screens 14 & 15 — Case Details + Case Timeline in one tabbed screen.
class CaseDetailsScreen extends ConsumerWidget {
  const CaseDetailsScreen({super.key, required this.reportId});
  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportStream = ref.watch(reportRepositoryProvider).watchReport(reportId);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Case Details'),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [Tab(text: 'Details'), Tab(text: 'Timeline')],
          ),
        ),
        body: SafeArea(
          child: StreamBuilder<ReportModel?>(
            stream: reportStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final report = snapshot.data;
              if (report == null) {
                return const Center(child: Text('Case not found.'));
              }
              return TabBarView(
                children: [
                  _DetailsTab(report: report),
                  _TimelineTab(reportId: reportId),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({required this.report});
  final ReportModel report;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(report.caseId ?? report.reportId,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              StatusChip(
                  label: report.status.label,
                  color: AppColors.statusInReview),
            ],
          ),
          const SizedBox(height: 20),
          _kv('Incident Type', report.incidentType),
          _kv('Location', report.location.address ?? 'Attached coordinates'),
          _kv('Reported On',
              report.createdAt?.toString().split('.').first ?? '—'),
          const SizedBox(height: 16),
          Text('Evidence (${report.evidence.length})',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (report.evidence.isEmpty)
            const Text('No evidence attached.',
                style: TextStyle(color: AppColors.textSecondary))
          else
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: report.evidence.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(report.evidence[i].fileUrl,
                      width: 80, height: 80, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                            width: 80,
                            height: 80,
                            color: AppColors.surfaceVariant,
                            child: const Icon(Icons.image_outlined),
                          )),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(k,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 2),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      );
}

class _TimelineTab extends ConsumerWidget {
  const _TimelineTab({required this.reportId});
  final String reportId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<TimelineEventModel>>(
      stream: ref.watch(reportRepositoryProvider).watchTimeline(reportId),
      builder: (context, snapshot) {
        final events = snapshot.data ?? const [];
        if (events.isEmpty) {
          return const Center(child: Text('No timeline events yet.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: events.length,
          itemBuilder: (_, i) {
            final e = events[i];
            final isLast = i == events.length - 1;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary),
                      ),
                      if (!isLast)
                        Expanded(
                            child: Container(
                                width: 2, color: AppColors.border)),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.message,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          if (e.createdAt != null)
                            Text(
                                e.createdAt!.toString().split('.').first,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
