import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/app_typography.dart';
import '../theme/app_brand.dart';

enum AppButtonVariant {
  primary,
  secondary,
  outline,
  accentOutline,
  inverse,
  ghost,
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final Widget? icon;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final VoidCallback? handler = isLoading ? null : onPressed;

    final spinnerColor = switch (variant) {
      AppButtonVariant.primary => colors.primaryForeground,
      AppButtonVariant.secondary => colors.secondaryForeground,
      AppButtonVariant.inverse => AppBrand.ink,
      _ => colors.foreground,
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: spinnerColor,
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Text(label, style: AppTypography.action),
      ],
    );

    final button = switch (variant) {
      AppButtonVariant.primary => ShadButton(
        height: height,
        onPressed: handler,
        child: content,
      ),
      AppButtonVariant.secondary => ShadButton.secondary(
        height: height,
        onPressed: handler,
        child: content,
      ),
      AppButtonVariant.outline => ShadButton.outline(
        height: height,
        onPressed: handler,
        child: content,
      ),
      AppButtonVariant.accentOutline => ShadButton.outline(
        height: height,
        onPressed: handler,
        decoration: ShadDecoration(
          border: ShadBorder.all(
            color: colors.primary,
            width: 1.5,
            radius: theme.radius,
          ),
        ),
        child: content,
      ),
      AppButtonVariant.inverse => ShadButton(
        height: height,
        onPressed: handler,
        backgroundColor: Colors.white,
        hoverBackgroundColor: Colors.white.withValues(alpha: 0.9),
        foregroundColor: AppBrand.ink,
        child: content,
      ),
      AppButtonVariant.ghost => ShadButton.ghost(
        height: height,
        onPressed: handler,
        child: content,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
