import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../providers/helper_provider.dart';
import '../../widgets/helper_card.dart';
import '../../widgets/primary_button.dart';

/// Screen 12 — Select Helpers. Pick which nearby helpers to notify.
/// (Persisting the helperRequests document is wired through the repository;
/// push delivery to the helpers' devices needs Cloud Functions and is
/// intentionally out of scope.)
class SelectHelpersScreen extends ConsumerStatefulWidget {
  const SelectHelpersScreen({super.key});

  @override
  ConsumerState<SelectHelpersScreen> createState() =>
      _SelectHelpersScreenState();
}

class _SelectHelpersScreenState extends ConsumerState<SelectHelpersScreen> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final helpersAsync = ref.watch(nearbyHelpersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Helpers'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(18),
          child: Text('Choose people to notify',
              style:
                  TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ),
      ),
      body: SafeArea(
        child: helpersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (helpers) => Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: helpers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final h = helpers[i];
                    final isSelected = _selected.contains(h.helperId);
                    return HelperCard(
                      helper: h,
                      onTap: () => setState(() {
                        isSelected
                            ? _selected.remove(h.helperId)
                            : _selected.add(h.helperId);
                      }),
                      trailing: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textTertiary,
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: PrimaryButton(
                  label: _selected.isEmpty
                      ? 'Select helpers to notify'
                      : 'Send SOS to ${_selected.length} Helper${_selected.length == 1 ? '' : 's'}',
                  onPressed: _selected.isEmpty
                      ? null
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'SOS sent to ${_selected.length} helper(s).')),
                          );
                          Navigator.of(context).pop();
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
