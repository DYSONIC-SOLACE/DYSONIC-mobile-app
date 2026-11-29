import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../data/auth/auth_user.dart';
import '../../../widget/user_avatar.dart';
import 'settings_surface.dart';

class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.user,
    required this.onTap,
  });

  final AuthUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final hasName = user.name != null && user.name!.isNotEmpty;

    return SettingsSurface(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: UserAvatar(
          name: user.name ?? user.email,
          imageUrl: user.image,
          radius: 24,
        ),
        title: Text(
          hasName ? user.name! : user.email,
          style: theme.textTheme.large,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: hasName
            ? Text(
                user.email,
                style: theme.textTheme.muted,
                overflow: TextOverflow.ellipsis,
              )
            : null,
      ),
    );
  }
}
