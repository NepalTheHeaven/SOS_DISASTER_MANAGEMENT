import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/helper_model.dart';
import 'status_chip.dart';

/// List row for a single helper: avatar, name, verification, distance,
/// plus an optional trailing widget (call button or selection check).
class HelperCard extends StatelessWidget {
  const HelperCard({
    super.key,
    required this.helper,
    this.trailing,
    this.onTap,
  });

  final HelperModel helper;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        radius: 24,
        backgroundImage:
            helper.photoUrl != null ? NetworkImage(helper.photoUrl!) : null,
        child: helper.photoUrl == null
            ? const Icon(Icons.person_outline)
            : null,
      ),
      title: Text(helper.name,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (helper.isPoliceVerified) const VerifiedBadge(),
          Text(
            helper.distanceKm != null
                ? '${helper.distanceKm!.toStringAsFixed(1)} km away'
                : 'Distance unknown',
            style: const TextStyle(
                fontSize: 12, color: AppColors.textTertiary),
          ),
        ],
      ),
      trailing: trailing,
    );
  }
}
