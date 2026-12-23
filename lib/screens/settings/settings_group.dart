import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/env.dart';
import '../../data/device/mock_device_repository.dart';
import '../../providers/device_providers.dart';
import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import '../account/widgets/delete_account_flow.dart';
import 'setting_item.dart';

void _toggleMockDevice(BuildContext context, WidgetRef ref) {
  final repository = ref.read(deviceRepositoryProvider);
  if (repository is! MockDeviceRepository) return;

  final registered = repository.toggle();
  ref.invalidate(deviceInfoProvider);
  ShadToaster.of(context).show(
    ShadToast(
      description: Text(
        registered ? 'Mock device registered' : 'Mock device removed',
      ),
    ),
  );
}

final settingsGroups = <SettingsGroup>[
  SettingsGroup(
    title: 'System Settings',
    items: [
      SettingsItem(
        label: 'Connection and Data',
        icon: LucideIcons.wifi,
        requiresDevice: true,
        onTap: (context, _) => context.push(AppRoutes.connection),
      ),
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
      SettingsItem(
        label: 'Password & Security',
        icon: LucideIcons.lock,
        onTap: (context, _) => context.push(AppRoutes.security),
      ),
      if (kDebugMode && Env.useMock)
        const SettingsItem(
          label: 'Toggle mock device (debug)',
          icon: LucideIcons.bug,
          onTap: _toggleMockDevice,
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
