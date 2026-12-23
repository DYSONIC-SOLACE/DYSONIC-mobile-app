import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/app_support.dart';
import '../../theme/app_brand.dart';

/// One row in the "Reach us" card.
@immutable
class SupportContact {
  const SupportContact({
    required this.icon,
    required this.label,
    required this.value,
    this.uri,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Opened when the row is tapped. null = the row is not tappable.
  final Uri? uri;
}

/// Everything shown in the "Reach us" card, in order.
final supportContacts = <SupportContact>[
  SupportContact(
    icon: LucideIcons.mail,
    label: 'Email',
    value: AppSupport.email,
    uri: Uri(
      scheme: 'mailto',
      path: AppSupport.email,
      query: 'subject=${Uri.encodeComponent('${AppBrand.name} support')}',
    ),
  ),
  SupportContact(
    icon: LucideIcons.phone,
    label: 'Phone',
    value: AppSupport.phoneDisplay,
    uri: Uri(scheme: 'tel', path: AppSupport.phoneDial),
  ),
  const SupportContact(
    icon: LucideIcons.clock,
    label: 'Support hours',
    value: AppSupport.hours,
  ),
];
