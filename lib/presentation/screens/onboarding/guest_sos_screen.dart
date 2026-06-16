import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/routing/routes.dart';
import '../../../providers/repository_providers.dart';
import '../../widgets/sos_button.dart';

/// Screen 3 — Guest SOS (no login). Raises an anonymous SOS request with
/// the device location, then navigates to the calling screen.
class GuestSosScreen extends ConsumerStatefulWidget {
  const GuestSosScreen({super.key});

  @override
  ConsumerState<GuestSosScreen> createState() => _GuestSosScreenState();
}

class _GuestSosScreenState extends ConsumerState<GuestSosScreen> {
  bool _sending = false;

  Future<void> _shareLiveLocation() async {
    try {
      final loc =
          await ref.read(locationServiceProvider).getCurrentLocation();
      final uri = Uri.parse(
          'https://maps.google.com/?q=${loc.latitude},${loc.longitude}');
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open maps app.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _raiseSos() async {
    setState(() => _sending = true);
    try {
      final location =
          await ref.read(locationServiceProvider).getCurrentLocation();
      final uid = ref.read(authRepositoryProvider).currentUser?.uid;

      await ref.read(sosRepositoryProvider).raiseSos(
            emergencyType: 'General',
            location: location,
            userType: UserType.guest,
            userId: uid,
            displayName: 'Unknown User',
          );
      if (mounted) {
        Navigator.of(context).pushNamed(Routes.sosCalling);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Guest SOS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context)
                .pushReplacementNamed(Routes.roleSelection),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Text('You are not logged in',
                style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const Spacer(),
            SosButton(
              onActivated: _sending ? () {} : _raiseSos,
            ),
            const SizedBox(height: 16),
            if (_sending)
              const Text('Sending SOS...',
                  style: TextStyle(color: AppColors.primary))
            else
              const Text(
                'Your location will be shared\nwith nearest responders',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context)
                        .pushNamed(Routes.emergencyDirectory),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Emergency Directory'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48)),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _shareLiveLocation,
                    icon: const Icon(Icons.share_location_outlined),
                    label: const Text('Share Live Location'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
