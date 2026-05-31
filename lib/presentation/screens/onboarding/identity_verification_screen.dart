import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/primary_button.dart';

/// Screen 7 — National ID verification. Uploads three images to Storage
/// via VerificationRepository, then marks the profile as pending.
class IdentityVerificationScreen extends ConsumerStatefulWidget {
  const IdentityVerificationScreen({super.key});

  @override
  ConsumerState<IdentityVerificationScreen> createState() =>
      _IdentityVerificationScreenState();
}

class _IdentityVerificationScreenState
    extends ConsumerState<IdentityVerificationScreen> {
  final _picker = ImagePicker();
  File? _nidFront;
  File? _nidBack;
  File? _selfie;
  bool _submitting = false;

  Future<void> _pick(void Function(File) assign,
      {bool camera = false}) async {
    final picked = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => assign(File(picked.path)));
  }

  Future<void> _submit() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    if (_nidFront == null || _nidBack == null || _selfie == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please add all three images first.')));
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(verificationRepositoryProvider).submitVerification(
            uid: uid,
            nidFront: _nidFront!,
            nidBack: _nidBack!,
            selfie: _selfie!,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Submitted for verification.')));
        Navigator.of(context).pop();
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
      appBar: AppBar(title: const Text('Verify Your Identity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('National ID verification',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              _UploadTile(
                label: 'Upload NID Front',
                file: _nidFront,
                onTap: () => _pick((f) => _nidFront = f),
              ),
              const SizedBox(height: 12),
              _UploadTile(
                label: 'Upload NID Back',
                file: _nidBack,
                onTap: () => _pick((f) => _nidBack = f),
              ),
              const SizedBox(height: 12),
              _UploadTile(
                label: 'Take Selfie',
                file: _selfie,
                icon: Icons.camera_alt_outlined,
                onTap: () => _pick((f) => _selfie = f, camera: true),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Submit for Verification',
                loading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadTile extends StatelessWidget {
  const _UploadTile({
    required this.label,
    required this.file,
    required this.onTap,
    this.icon = Icons.upload_file_outlined,
  });

  final String label;
  final File? file;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: file != null ? AppColors.success : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            if (file != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(file!,
                    width: 44, height: 44, fit: BoxFit.cover),
              )
            else
              Icon(icon, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
            Icon(
              file != null ? Icons.check_circle : Icons.chevron_right,
              color:
                  file != null ? AppColors.success : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
