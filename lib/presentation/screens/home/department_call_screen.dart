import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Screen 26 — Department Call Screen. An in-app "calling..." UI for a
/// selected emergency department. The actual dial is delegated to the OS
/// dialer via url_launcher from the directory; this screen represents the
/// connecting state with speaker/mute/keypad controls.
class DepartmentCallScreen extends StatelessWidget {
  const DepartmentCallScreen({
    super.key,
    required this.department,
    required this.number,
  });

  final String department;
  final String number;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Call')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: AppColors.primary),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(number,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold)),
                      Text(department,
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Calling...',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 40),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallControl(icon: Icons.volume_up_outlined, label: 'Speaker'),
                  _CallControl(icon: Icons.mic_off_outlined, label: 'Mute'),
                  _CallControl(icon: Icons.dialpad_outlined, label: 'Keypad'),
                ],
              ),
              const Spacer(),
              FloatingActionButton(
                onPressed: () => Navigator.of(context).maybePop(),
                backgroundColor: AppColors.error,
                child: const Icon(Icons.call_end, color: Colors.white),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallControl extends StatelessWidget {
  const _CallControl({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceVariant,
          ),
          child: Icon(icon, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
