import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/primary_button.dart';
import 'evidence_upload_screen.dart';

/// Screen 16 — Report Incident. Captures type + description + location,
/// creates the report, then continues to evidence upload.
class ReportIncidentScreen extends ConsumerStatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  ConsumerState<ReportIncidentScreen> createState() =>
      _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends ConsumerState<ReportIncidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  String _type = 'Domestic Violence';
  bool _submitting = false;

  static const _types = [
    'Domestic Violence',
    'Harassment',
    'Theft',
    'Accident',
    'Assault',
    'Other',
  ];

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() => _submitting = true);
    try {
      final location =
          await ref.read(locationServiceProvider).getCurrentLocation();
      final reportId = await ref.read(reportRepositoryProvider).createReport(
            userId: uid,
            userName: profile?.fullName ?? 'User',
            incidentType: _type,
            description: _descCtrl.text.trim(),
            location: location,
          );
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => EvidenceUploadScreen(reportId: reportId),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Incident')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Describe what happened',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                const Text('Incident Type',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  items: _types
                      .map((t) =>
                          DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                const SizedBox(height: 16),
                const Text('Description',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 4,
                  validator: Validators.description,
                  decoration: const InputDecoration(
                      hintText: 'He shouted and physically assaulted me...'),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          color: AppColors.primary),
                      SizedBox(width: 10),
                      Expanded(
                          child: Text(
                              'Your current location will be attached')),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Next',
                  loading: _submitting,
                  onPressed: _next,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
