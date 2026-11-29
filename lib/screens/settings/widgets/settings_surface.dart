import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Rounded card with a soft shadow. Clips children so ripples stay inside.
class SettingsSurface extends StatelessWidget {
  const SettingsSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: theme.radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: theme.colorScheme.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: theme.radius,
          side: BorderSide(color: theme.colorScheme.border),
        ),
        child: child,
      ),
    );
  }
}
