import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../providers/session_provider.dart';
import '../../../providers/setting_provider.dart';
import '../../../widget/coming_soon.dart';
import '../setting_item.dart';
import 'settings_surface.dart';

class SettingsGroupSection extends ConsumerWidget {
  const SettingsGroupSection({super.key, required this.group});

  final SettingsGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider)?.user.role;
    final settings = ref.watch(settingsProvider);
    final theme = ShadTheme.of(context);

    if (role == null) return const SizedBox.shrink();

    final items = group.items.where((i) => i.isVisibleFor(role)).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (group.title != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(group.title!, style: theme.textTheme.large),
          ),
          const SizedBox(height: 12),
        ],
        SettingsSurface(
          child: Column(
            children: [
              for (final (index, item) in items.indexed) ...[
                if (index > 0)
                  Divider(height: 1, color: theme.colorScheme.border),
                _SettingsTile(
                  item: item,
                  value: item.value?.call(settings),
                  onTap: () => item.onTap != null
                      ? item.onTap!(context, ref)
                      : showComingSoon(context),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.item, required this.onTap, this.value});

  final SettingsItem item;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final textTheme = ShadTheme.of(context).textTheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
        child: Icon(item.icon, size: 18, color: colors.foreground),
      ),
      title: Text(item.label, style: textTheme.small),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) ...[
            Text(value!, style: textTheme.muted),
            const SizedBox(width: 8),
          ],
          Icon(
            LucideIcons.chevronRight,
            size: 18,
            color: colors.mutedForeground,
          ),
        ],
      ),
    );
  }
}
