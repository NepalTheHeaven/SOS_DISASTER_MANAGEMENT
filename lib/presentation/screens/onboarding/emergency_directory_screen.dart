import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/emergency_number_model.dart';
import '../../../providers/directory_provider.dart';
import '../../../providers/repository_providers.dart';

/// Screens 4 & 25 — Emergency Directory. Lists dialable departments
/// (Ambulance, Police, Fire...) read from Firestore; tap to call.
class EmergencyDirectoryScreen extends ConsumerStatefulWidget {
  const EmergencyDirectoryScreen({super.key, this.cityId = kDefaultCityId});
  final String cityId;

  @override
  ConsumerState<EmergencyDirectoryScreen> createState() =>
      _EmergencyDirectoryScreenState();
}

class _EmergencyDirectoryScreenState
    extends ConsumerState<EmergencyDirectoryScreen> {
  String _query = '';

  Future<void> _dial(String number) async {
    try {
      await ref.read(emergencyDirectoryRepositoryProvider).dial(number);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  IconData _iconFor(String? key) {
    switch (key) {
      case 'ambulance':
        return Icons.local_hospital_outlined;
      case 'fire':
        return Icons.local_fire_department_outlined;
      case 'police':
        return Icons.local_police_outlined;
      case 'women':
        return Icons.woman_outlined;
      case 'disaster':
        return Icons.warning_amber_outlined;
      case 'cyber':
        return Icons.computer_outlined;
      case 'hospital':
        return Icons.medical_services_outlined;
      default:
        return Icons.call_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final directory = ref.watch(emergencyDirectoryProvider(widget.cityId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Directory'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: Text('Call any department',
              style:
                  TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Search department',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: directory.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (dir) {
                  if (dir == null) {
                    return const Center(
                        child: Text('No directory configured for this area.'));
                  }
                  final contacts = dir.contacts
                      .where((c) => c.label.toLowerCase().contains(_query))
                      .toList();
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: contacts.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final EmergencyContact c = contacts[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.1),
                          child: Icon(_iconFor(c.iconKey),
                              color: AppColors.primary),
                        ),
                        title: Text(c.label,
                            style:
                                const TextStyle(fontWeight: FontWeight.w500)),
                        trailing: Text(
                          c.number,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        onTap: () => _dial(c.number),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
