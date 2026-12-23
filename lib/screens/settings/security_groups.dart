import 'package:shadcn_ui/shadcn_ui.dart';

import '../account/widgets/change_password_dialog.dart';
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
        onTap: (context, _) => showChangePasswordDialog(context),
      ),
    ],
  ),
];
