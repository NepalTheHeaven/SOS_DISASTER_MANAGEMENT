import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routing/routes.dart';
import '../../../providers/auth_provider.dart';

/// Screen 2 — "How would you like to continue?" Guest vs full account.
class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  Future<void> _continueAsGuest(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(authControllerProvider.notifier).continueAsGuest();
    if (ok && context.mounted) {
      Navigator.of(context).pushReplacementNamed(Routes.guestSos);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  const Text(
                    'How would you\nlike to continue?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 48),
                  _OptionCard(
                    filled: true,
                    icon: Icons.person_outline,
                    title: 'Continue as Guest',
                    subtitle: 'Press SOS without login',
                    onTap: loading ? null : () => _continueAsGuest(context, ref),
                  ),
                  const SizedBox(height: 16),
                  _OptionCard(
                    filled: false,
                    icon: Icons.login,
                    title: 'Login / Sign Up',
                    subtitle: 'Access all features',
                    onTap: () => Navigator.of(context).pushNamed(Routes.login),
                  ),
                  const Spacer(),
                  const Icon(Icons.location_on_outlined,
                      color: AppColors.textTertiary),
                  const SizedBox(height: 8),
                  const Text(
                    'Your safety is our priority',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.filled,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool filled;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = filled ? AppColors.primary : AppColors.surface;
    final fg = filled ? Colors.white : AppColors.textPrimary;
    final subFg = filled ? Colors.white70 : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: filled ? null : Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: filled ? Colors.white : AppColors.primary,
                size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: fg,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(color: subFg, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: filled ? Colors.white : AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
