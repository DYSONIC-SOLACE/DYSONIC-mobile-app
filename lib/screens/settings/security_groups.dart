import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import 'setting_item.dart';

/// Everything shown on the Password & Security screen, in order.
/// An item without `onTap` shows the "Coming soon" toast.
final securityGroups = <SettingsGroup>[
  SettingsGroup(
    title: 'Security Info',
    items: [
      SettingsItem(
        label: 'Change Password',
        icon: LucideIcons.lock,
        onTap: (context, _) => context.push(AppRoutes.changePassword),
      ),
    ],
  ),
];