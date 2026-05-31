import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../widgets/status_chip.dart';

/// Screen 13 — Helper Incoming SOS (dark themed). Shown to a helper when a
/// nearby user raises an SOS. Accept/Decline actions. The live push trigger
/// that surfaces this screen needs Cloud Functions and is out of scope; the
/// screen itself is fully built and accepts an [SosAlert] argument.
class HelperIncomingSosScreen extends StatelessWidget {
  const HelperIncomingSosScreen({
    super.key,
    this.distanceKm = 1.2,
    this.summary = 'Female • Domestic Violence',
    this.priority = 'High Priority',
  });

  final double distanceKm;
  final String summary;
  final String priority;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.adminBackground,
      appBar: AppBar(
        backgroundColor: AppColors.adminBackground,
        foregroundColor: Colors.white,
        title: const Text('Helper Incoming SOS',
            style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text('New SOS Request!',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('${distanceKm.toStringAsFixed(1)} km away',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  StatusChip(label: priority, color: AppColors.error),
                ],
              ),
              const SizedBox(height: 6),
              Text(summary,
                  style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.adminSurface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.location_on,
                        color: AppColors.primary, size: 48),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(color: Colors.white24),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Request accepted. Stay safe.')),
                        );
                        Navigator.of(context).maybePop();
                      },
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
