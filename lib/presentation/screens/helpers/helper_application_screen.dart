import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routing/routes.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/primary_button.dart';

/// Screens 22 & 23 — Apply as Helper, then Application Submitted.
/// Uploads the police permission letter and creates a pending application.
class HelperApplicationScreen extends ConsumerStatefulWidget {
  const HelperApplicationScreen({super.key});

  @override
  ConsumerState<HelperApplicationScreen> createState() =>
      _HelperApplicationScreenState();
}

class _HelperApplicationScreenState
    extends ConsumerState<HelperApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _picker = ImagePicker();
  File? _letter;
  bool _submitting = false;
  String? _applicationId;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    if (profile != null) {
      _nameCtrl.text = profile.fullName;
      _phoneCtrl.text = profile.phone;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLetter() async {
    final picked = await _picker.pickImage(
        source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _letter = File(picked.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_letter == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please attach your police permission letter.')));
      return;
    }
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() => _submitting = true);
    try {
      final id = await ref.read(helperRepositoryProvider).submitApplication(
            uid: uid,
            fullName: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            policePermissionLetter: _letter!,
          );
      setState(() => _applicationId = id);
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
    if (_applicationId != null) return _buildSubmitted(_applicationId!);

    return Scaffold(
      appBar: AppBar(title: const Text('Apply as Helper')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Help others in your community',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                _label('Full Name'),
                TextFormField(
                  controller: _nameCtrl,
                  validator: Validators.fullName,
                ),
                const SizedBox(height: 16),
                _label('Phone Number'),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                _label('Police Permission Letter'),
                InkWell(
                  onTap: _pickLetter,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _letter != null
                              ? AppColors.success
                              : AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                            _letter != null
                                ? Icons.check_circle
                                : Icons.attach_file,
                            color: _letter != null
                                ? AppColors.success
                                : AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                              _letter != null
                                  ? 'Letter attached'
                                  : 'Attach permission letter',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Start Application',
                  loading: _submitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitted(String id) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.success),
                child: const Icon(Icons.check, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 24),
              const Text('Helper Application Submitted',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Your application has been submitted successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Text('Application ID',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(id,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    const Text('Status: Pending Review',
                        style: TextStyle(color: AppColors.statusPending)),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Go to Home',
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil(Routes.home, (_) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      );
}
