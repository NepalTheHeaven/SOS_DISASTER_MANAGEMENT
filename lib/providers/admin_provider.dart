import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/report_model.dart';
import '../data/models/sos_request_model.dart';
import 'repository_providers.dart';

/// All reports, newest first — drives the admin dashboard list + counts.
final allReportsProvider = StreamProvider<List<ReportModel>>((ref) {
  return ref.watch(reportRepositoryProvider).watchAllReports();
});

/// Active SOS requests for the admin dashboard.
final activeSosProvider = StreamProvider<List<SosRequestModel>>((ref) {
  return ref.watch(sosRepositoryProvider).watchActive();
});
