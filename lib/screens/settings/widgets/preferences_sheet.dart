import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../providers/setting_provider.dart';
import '../../../theme/app_palette.dart';

Future<void> showPreferencesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const PreferencesSheet(),
  );
}

class PreferencesSheet extends ConsumerWidget {
  const PreferencesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Preferences', style: theme.textTheme.h4),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppPalette.colorBlindSafe.label),
              subtitle: const Text(
                'Uses colors that are easier to tell apart.',
              ),
              value: settings.palette == AppPalette.colorBlindSafe,
              onChanged: (enabled) => notifier.setPalette(
                enabled ? AppPalette.colorBlindSafe : AppPalette.standard,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
