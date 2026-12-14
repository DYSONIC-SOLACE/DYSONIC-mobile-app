import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/notification_pref.dart';
import '../../providers/setting_provider.dart';
import '../../router/app_routes.dart';
import '../../theme/app_palette.dart';
import '../../widget/app_section.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import 'widgets/settings_surface.dart';
import 'widgets/theme_mode_sheet.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ShadTheme.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    const entranceOffset = Offset(0, 16);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Preference', style: theme.textTheme.h4),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () => _back(context),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              StaggeredEntrance(
                index: 0,
                offset: entranceOffset,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: AppSection(
                    title: 'Notifications',
                    children: [
                      _Rows(
                        children: [
                          for (final pref in NotificationPref.values)
                            _SwitchRow(
                              title: pref.label,
                              value: settings.isEnabled(pref),
                              onChanged: (enabled) => notifier.setNotification(
                                pref,
                                enabled: enabled,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              StaggeredEntrance(
                index: 1,
                offset: entranceOffset,
                child: AppSection(
                  title: 'Appearance',
                  children: [
                    _Rows(
                      children: [
                        _ValueRow(
                          title: 'Theme',
                          value: settings.themeMode.label,
                          onTap: () => showThemeModeSheet(context),
                        ),
                        _SwitchRow(
                          title: AppPalette.colorBlindSafe.label,
                          subtitle:
                              'Uses colors that are easier to tell apart.',
                          value: settings.palette == AppPalette.colorBlindSafe,
                          onChanged: (enabled) => notifier.setPalette(
                            enabled
                                ? AppPalette.colorBlindSafe
                                : AppPalette.standard,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card of rows with dividers between them.
class _Rows extends StatelessWidget {
  const _Rows({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final border = ShadTheme.of(context).colorScheme.border;

    return SettingsSurface(
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) Divider(height: 1, color: border),
            child,
          ],
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = ShadTheme.of(context).textTheme;

    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(title, style: textTheme.small),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(title, style: theme.textTheme.small),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: theme.textTheme.muted),
          const SizedBox(width: 8),
          Icon(
            LucideIcons.chevronRight,
            size: 18,
            color: theme.colorScheme.mutedForeground,
          ),
        ],
      ),
    );
  }
}
