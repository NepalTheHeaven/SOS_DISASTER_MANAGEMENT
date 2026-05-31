import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Small rounded pill showing a colored status label, e.g. "In Review".
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Verified badge (green check) used next to names.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.label = 'Police Verified'});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 3),
        const Icon(Icons.verified, size: 14, color: AppColors.success),
      ],
    );
  }
}
