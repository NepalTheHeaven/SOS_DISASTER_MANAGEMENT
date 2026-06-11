import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routing/routes.dart';
import '../../../data/models/evidence_model.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/primary_button.dart';

/// Screens 17–20 combined — pick evidence, upload with a live progress
/// indicator, and show the generated SHA-256 hash on success.
class EvidenceUploadScreen extends ConsumerStatefulWidget {
  const EvidenceUploadScreen({super.key, required this.reportId});
  final String reportId;

  @override
  ConsumerState<EvidenceUploadScreen> createState() =>
      _EvidenceUploadScreenState();
}

class _EvidenceUploadScreenState extends ConsumerState<EvidenceUploadScreen> {
  final _picker = ImagePicker();
  final List<File> _files = [];
  double _progress = 0;
  bool _uploading = false;
  EvidenceModel? _lastHash;

  Future<void> _addFiles() async {
    final picked = await _picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() => _files.addAll(picked.map((x) => File(x.path))));
    }
  }

  Future<void> _upload() async {
    if (_files.isEmpty) return;
    setState(() {
      _uploading = true;
      _progress = 0;
    });

    try {
      final repo = ref.read(reportRepositoryProvider);
      EvidenceModel? last;
      for (var i = 0; i < _files.length; i++) {
        final file = _files[i];
        last = await repo.uploadEvidence(
          reportId: widget.reportId,
          file: file,
          fileName: 'evidence_$i.jpg',
          onProgress: (p) => setState(() {
            _progress = (i + p) / _files.length;
          }),
        );
      }
      setState(() => _lastHash = last);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_lastHash != null) return _buildHashSuccess(_lastHash!);
    if (_uploading) return _buildProgress();
    return _buildPicker();
  }

  // Screen 18 — Evidence Upload (picker grid).
  Widget _buildPicker() {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Evidence')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Up to 10 files',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: _files.length + 1,
                  itemBuilder: (_, i) {
                    if (i == _files.length) {
                      return InkWell(
                        onTap: _addFiles,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, color: AppColors.primary),
                              SizedBox(height: 4),
                              Text('Add More',
                                  style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    }
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_files[i], fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _files.removeAt(i)),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              PrimaryButton(
                label: 'Upload',
                onPressed: _files.isEmpty ? null : _upload,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Screen 19 — Upload Progress.
  Widget _buildProgress() {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Progress')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_upload_outlined,
                  size: 88, color: AppColors.primary),
              const SizedBox(height: 32),
              LinearProgressIndicator(
                value: _progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 12),
              Text('${(_progress * 100).toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Uploading and hashing your evidence...',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                        child: Text("Please don't close the app or go back.",
                            style: TextStyle(fontSize: 13))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Screen 20 — Hash Generated Success.
  Widget _buildHashSuccess(EvidenceModel evidence) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.success),
                child: const Icon(Icons.check, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 20),
              const Text('Evidence Secured!',
                  style:
                      TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text('SHA-256 Hash Generated',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              _InfoRow(label: 'Hash', value: evidence.shortHash, copyable: true),
              _InfoRow(
                label: 'Timestamp',
                value: evidence.timestamp?.toString() ?? '—',
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Continue',
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil(Routes.home, (_) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.label, required this.value, this.copyable = false});
  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text('$label  ',
              style: const TextStyle(color: AppColors.textSecondary)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontFamily: 'monospace', fontWeight: FontWeight.w500)),
          ),
          if (copyable)
            const Icon(Icons.copy, size: 16, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}
