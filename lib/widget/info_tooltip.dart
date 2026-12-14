import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Small ⓘ icon that shows [message] in a tooltip when tapped.
class InfoTooltip extends StatelessWidget {
  const InfoTooltip({super.key, required this.message, this.color});

  final String message;

  /// Icon color. Defaults to the muted foreground.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;

    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 5),
      preferBelow: false,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      textStyle: theme.textTheme.small.copyWith(
        color: colors.background,
        height: 1.4,
      ),
      decoration: BoxDecoration(
        color: colors.foreground,
        borderRadius: BorderRadius.circular(12),
      ),
      // The padding enlarges the tap target.
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          LucideIcons.info,
          size: 16,
          color: color ?? colors.mutedForeground,
        ),
      ),
    );
  }
}
