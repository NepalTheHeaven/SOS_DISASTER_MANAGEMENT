import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/routing/routes.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/status_chip.dart';

/// Profile screen. Shows the signed-in user, verification status, and entry
/// points to identity verification, helper application, and admin (if admin).
/// Embeddable in the home shell (no app bar) or standalone.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.embedded = false});
  final bool embedded;

  ({String label, Color color}) _verificationChip(VerificationStatus s) {
    switch (s) {
      case VerificationStatus.verified:
        return (label: 'Verified', color: AppColors.statusVerified);
      case VerificationStatus.pending:
        return (label: 'Pending', color: AppColors.statusPending);
      case VerificationStatus.rejected:
        return (label: 'Rejected', color: AppColors.statusRejected);
      case VerificationStatus.notSubmitted:
        return (label: 'Not Submitted', color: AppColors.textTertiary);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    final body = profileAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (profile) {
        if (profile == null) {
          return const Center(child: Text('Not signed in.'));
        }
        final chip = _verificationChip(profile.verificationStatus);

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundImage: profile.photoUrl != null
                        ? NetworkImage(profile.photoUrl!)
                        : null,
                    child: profile.photoUrl == null
                        ? const Icon(Icons.person_outline, size: 44)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(profile.fullName,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  if (profile.isVerified)
                    const VerifiedBadge(label: 'Verified Citizen'),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _tile(Icons.phone_outlined, 'Phone', profile.phone),
            if (profile.email != null)
              _tile(Icons.email_outlined, 'Email', profile.email!),
            _tile(Icons.badge_outlined, 'Role',
                profile.role.name[0].toUpperCase() +
                    profile.role.name.substring(1)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 12),
                  const Expanded(
                      child: Text('Identity Verification',
                          style: TextStyle(fontWeight: FontWeight.w600))),
                  StatusChip(label: chip.label, color: chip.color),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (profile.verificationStatus ==
                    VerificationStatus.notSubmitted ||
                profile.verificationStatus == VerificationStatus.rejected)
              _actionTile(
                context,
                icon: Icons.upload_file_outlined,
                label: 'Verify Your Identity',
                onTap: () => Navigator.of(context)
                    .pushNamed(Routes.identityVerification),
              ),
            if (!profile.isHelper)
              _actionTile(
                context,
                icon: Icons.volunteer_activism_outlined,
                label: 'Apply as Helper',
                onTap: () => Navigator.of(context)
                    .pushNamed(Routes.helperApplication),
              ),
            if (profile.isAdmin)
              _actionTile(
                context,
                icon: Icons.dashboard_outlined,
                label: 'Admin Dashboard',
                onTap: () =>
                    Navigator.of(context).pushNamed(Routes.adminDashboard),
              ),
            const SizedBox(height: 12),
            _actionTile(
              context,
              icon: Icons.logout,
              label: 'Sign Out',
              destructive: true,
              onTap: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      Routes.roleSelection, (_) => false);
                }
              },
            ),
          ],
        );
      },
    );

    if (embedded) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(child: body),
    );
  }

  Widget _tile(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text('$label: ',
                style: const TextStyle(color: AppColors.textSecondary)),
            Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      );

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final color = destructive ? AppColors.error : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Icon(icon, color: destructive ? AppColors.error : AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: color)),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}
