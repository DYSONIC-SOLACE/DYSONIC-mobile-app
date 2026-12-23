import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../data/auth/auth_user.dart';

/// One tab in the bottom navigation bar.
///
/// No [icon] = shown as text. With an [icon] = shown as an icon only
/// ([label] is then used for accessibility).
class NavDestination {
  const NavDestination({
    required this.label,
    this.icon,
    this.roles, // null = visible to everyone
  });

  final String label;
  final IconData? icon;
  final Set<UserRole>? roles;

  bool isVisibleFor(UserRole role) => roles == null || roles!.contains(role);
}

/// The order here must match the branch order in app_router.dart.
/// To add a tab: add an entry here and a matching branch there.
const navDestinations = <NavDestination>[
  NavDestination(label: 'Home', icon: LucideIcons.house),
  NavDestination(
    label: 'Status',
    icon: LucideIcons.activity,
  ), // was 'Dashboard'
  NavDestination(label: 'Settings', icon: LucideIcons.settings),
];
