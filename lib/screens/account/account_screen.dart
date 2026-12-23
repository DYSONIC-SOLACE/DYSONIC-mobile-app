import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../data/auth/auth_user.dart';
import '../../providers/session_provider.dart';
import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import '../../widget/soft_gradient_background.dart';
import '../../widget/staggered_entrance.dart';
import '../../widget/user_avatar.dart';
import '../settings/widgets/settings_surface.dart';
import 'widgets/avatar_picker_sheet.dart';
import 'widgets/edit_name_dialog.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider)?.user;
    final theme = ShadTheme.of(context);

    // The router redirects to login when signed out; this only covers the
    // frame between sign-out and the redirect.
    if (user == null) return const SizedBox.shrink();

    final isDark = theme.brightness == Brightness.dark;
    final divider = AppBrand.yellow.withValues(alpha: 0.6);
    final sectionColor = isDark ? AppBrand.yellow : AppBrand.goldText;
    const entranceOffset = Offset(0, 16);

    final rows = <Widget>[
      _InfoRow(
        label: 'User name',
        value: (user.name?.isNotEmpty ?? false) ? user.name! : 'Not set',
        onTap: () => showEditNameDialog(context, initialName: user.name ?? ''),
      ),
      _InfoRow(label: 'Email', value: user.email),
      if (user.createdAt != null)
        _InfoRow(
          label: 'Member since',
          value: MaterialLocalizations.of(
            context,
          ).formatMediumDate(user.createdAt!.toLocal()),
        ),
    ];

    return SoftGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          centerTitle: true,
          title: Text('Account Profile', style: theme.textTheme.h4),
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
                child: _AccountHeader(
                  user: user,
                  onChangeAvatar: () => showAvatarPicker(context),
                ),
              ),
              const SizedBox(height: 32),
              StaggeredEntrance(
                index: 1,
                offset: entranceOffset,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'Personal Info',
                        style: theme.textTheme.large.copyWith(
                          color: sectionColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SettingsSurface(
                      child: Column(
                        children: [
                          for (final (index, row) in rows.indexed) ...[
                            if (index > 0) Divider(height: 1, color: divider),
                            row,
                          ],
                        ],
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

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.user, required this.onChangeAvatar});

  final AuthUser user;
  final VoidCallback onChangeAvatar;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Change avatar',
          child: InkResponse(
            onTap: onChangeAvatar,
            customBorder: const CircleBorder(),
            child: Stack(
              children: [
                UserAvatar(
                  name: user.name ?? user.email,
                  imageUrl: user.image,
                  radius: 44,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: theme.colorScheme.primary,
                    child: Icon(
                      LucideIcons.pencil,
                      size: 14,
                      color: theme.colorScheme.primaryForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (user.emailVerified)
          const ShadBadge.secondary(child: Text('Email verified'))
        else
          const ShadBadge.destructive(child: Text('Email not verified')),
      ],
    );
  }
}

/// Label on the left, value on the right. Tappable when [onTap] is set.
/// Must sit inside a Material (SettingsSurface provides one).
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Text(
              label,
              style: theme.textTheme.small.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
