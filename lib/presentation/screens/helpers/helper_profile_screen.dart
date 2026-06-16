import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/helper_model.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_chip.dart';

/// Screen 21 — Helper Profile. Loaded by helperId; shows rating, skills,
/// availability, and call/message actions.
class HelperProfileScreen extends ConsumerWidget {
  const HelperProfileScreen({super.key, required this.helperId});
  final String helperId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final future = ref.watch(helperRepositoryProvider).getHelper(helperId);

    return Scaffold(
      appBar: AppBar(title: const Text('Helper Profile')),
      body: SafeArea(
        child: FutureBuilder<HelperModel?>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final helper = snapshot.data;
            if (helper == null) {
              return const Center(child: Text('Helper not found.'));
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: helper.photoUrl != null
                        ? NetworkImage(helper.photoUrl!)
                        : null,
                    child: helper.photoUrl == null
                        ? const Icon(Icons.person_outline, size: 48)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(helper.name,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  if (helper.isPoliceVerified) const VerifiedBadge(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text('${helper.rating}  (${helper.helpCount} Helps)',
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 16),
                      StatusChip(
                        label: helper.isAvailable ? 'Online' : 'Offline',
                        color: helper.isAvailable
                            ? AppColors.success
                            : AppColors.textTertiary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (helper.about != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(helper.about!,
                          style: const TextStyle(
                              color: AppColors.textSecondary)),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (helper.distanceKm != null)
                    _row('Distance',
                        '${helper.distanceKm!.toStringAsFixed(1)} km away'),
                  const SizedBox(height: 16),
                  if (helper.skills.isNotEmpty) ...[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Skills',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: helper.skills
                          .map((s) => Chip(label: Text(s)))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Call',
                          icon: Icons.call,
                          onPressed: () => ref
                              .read(emergencyDirectoryRepositoryProvider)
                              .dial(helper.phone),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SecondaryButton(
                          label: 'Message',
                          icon: Icons.message_outlined,
                          onPressed: () => launchUrl(
                            Uri(scheme: 'sms', path: helper.phone),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      );
}
