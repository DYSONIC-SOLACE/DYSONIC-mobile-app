import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_brand.dart';
import '../support_contacts.dart';

/// One row of the "Reach us" card. Must sit inside a Material (SettingsSurface
/// provides one) so the tap ripple works.
class SupportContactTile extends StatelessWidget {
  const SupportContactTile({super.key, required this.contact, this.onTap});

  final SupportContact contact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = isDark ? AppBrand.yellow : AppBrand.goldText;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppBrand.yellow.withValues(alpha: 0.35),
              ),
              child: Icon(contact.icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(contact.label, style: theme.textTheme.muted),
                  const SizedBox(height: 2),
                  Text(
                    contact.value,
                    style: theme.textTheme.p.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
