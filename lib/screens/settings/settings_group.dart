import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import 'setting_item.dart';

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
      const SettingsItem(label: 'Session', icon: LucideIcons.laptop),
      SettingsItem(
        label: 'Account Profile',
        icon: LucideIcons.user,
        onTap: (context, _) => context.go(AppRoutes.account),
      ),
    ],
  ),
  SettingsGroup(
    items: [
      const SettingsItem(label: 'FAQs', icon: LucideIcons.lifeBuoy),
      SettingsItem(label: 'About ${AppBrand.name}', icon: LucideIcons.info),
    ],
  ),
  SettingsGroup(
    items: [
      const SettingsItem(label: 'FAQs', icon: LucideIcons.lifeBuoy),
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
    items: [
      const SettingsItem(label: 'FAQs', icon: LucideIcons.lifeBuoy),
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
];
