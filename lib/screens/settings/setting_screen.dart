import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../providers/session_provider.dart';
import '../../router/app_routes.dart';
import '../../widget/app_button.dart';
import '../../widget/app_tab_header.dart';
import '../../widget/confirm_dialog.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import 'settings_group.dart';
import 'widgets/settings_group_section.dart';
import 'widgets/settings_profile_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showSignOutDialog(context);
    if (!confirmed || !context.mounted) return;
    await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider)?.user;
    // The router redirects to login when signed out; this only covers the
    // frame between sign-out and the redirect.
    if (user == null) return const SizedBox.shrink();

    const entranceOffset = Offset(0, 16);

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const AppTabHeader(title: 'Settings'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: [
                    StaggeredEntrance(
                      index: 0,
                      offset: entranceOffset,
                      child: SettingsProfileCard(
                        user: user,
                        onTap: () => context.go(AppRoutes.account),
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (final (index, group) in settingsGroups.indexed)
                      StaggeredEntrance(
                        index: index + 1,
                        offset: entranceOffset,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: SettingsGroupSection(group: group),
                        ),
                      ),
                    StaggeredEntrance(
                      index: settingsGroups.length + 1,
                      offset: entranceOffset,
                      child: AppButton(
                        label: 'Sign Out',
                        icon: const Icon(LucideIcons.logOut, size: 18),
                        onPressed: () => _signOut(context, ref),
                      ),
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
