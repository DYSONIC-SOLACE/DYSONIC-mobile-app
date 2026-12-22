import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_settings.dart';
import '../../data/auth/auth_user.dart';

typedef SettingsAction = void Function(BuildContext context, WidgetRef ref);

/// One row in the Settings list.
@immutable
class SettingsItem {
  const SettingsItem({
    required this.label,
    required this.icon,
    this.onTap, // null = "Coming soon" toast
    this.requiresDevice = false, // in the constructor
    this.value,
    this.roles, // null = visible to everyone
  });

  final String label;
  final IconData icon;
  final SettingsAction? onTap;

  /// Optional text  shown before the chevron (e.g. the current theme).
  final String Function(AppSettings settings)? value;

  final Set<UserRole>? roles;

  bool isVisibleFor(UserRole role) => roles == null || roles!.contains(role);
  final bool requiresDevice; // with the other fields
}

/// A rounded card of rows, with an optional heading above it.
@immutable
class SettingsGroup {
  const SettingsGroup({this.title, required this.items, this.isDanger = false});

  final String? title;
  final List<SettingsItem> items;

  /// Draws the heading and every row in the destructive (red) color.
  final bool isDanger;
}
