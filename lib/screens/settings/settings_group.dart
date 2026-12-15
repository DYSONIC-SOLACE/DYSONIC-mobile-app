import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import '../account/widgets/delete_account_flow.dart';
import 'setting_item.dart';

/// Everything shown on the Settings screen, in order.
/// An item without `onTap` shows the "Coming soon" toast.
final settingsGroups = <SettingsGroup>[
  SettingsGroup(
    title: 'System Settings',
    items: [
      SettingsItem(
        label: 'Password & Security',
        icon: LucideIcons.lock,
        onTap: (context, _) => context.push(AppRoutes.changePassword),
      ),
      const SettingsItem(label: 'Connection and Data', icon: LucideIcons.wifi),
      SettingsItem(
        label: 'Preference',
        icon: LucideIcons.slidersHorizontal,
        onTap: (context, _) => context.push(AppRoutes.preferences),
      ),
      SettingsItem(
        label: 'Account Profile',
        icon: LucideIcons.user,
        onTap: (context, _) => context.push(AppRoutes.account),
      ),
    ],
  ),
  SettingsGroup(
    items: [
      SettingsItem(
        label: 'FAQs',
        icon: LucideIcons.lifeBuoy,
        onTap: (context, _) => context.push(AppRoutes.faqs),
      ),
      SettingsItem(label: 'About ${AppBrand.name}', icon: LucideIcons.info),
      SettingsItem(
        label: 'Terms and Conditions',
        icon: LucideIcons.fileText,
        onTap: (context, _) => context.push(AppRoutes.terms),
      ),
      SettingsItem(
        label: 'Privacy Policy',
        icon: LucideIcons.shieldCheck,
        onTap: (context, _) => context.push(AppRoutes.privacy),
      ),
    ],
  ),
  SettingsGroup(
    title: 'Danger Zone',
    isDanger: true,
    items: [
      SettingsItem(
        label: 'Delete account',
        icon: LucideIcons.trash2,
        onTap: (context, _) => startDeleteAccountFlow(context),
      ),
    ],
  ),
];