import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_brand.dart';

/// The meaning behind a status color. Screens pick a tone; the color is
/// decided here, so light/dark and palette tweaks live in one place.
enum StatusTone {
  neutral,
  good,
  info,
  warning,
  critical;

  Color resolve(ShadThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;

    return switch (this) {
      StatusTone.neutral => colors.foreground,
      StatusTone.good =>
        isDark ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32),
      StatusTone.info =>
        isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
      StatusTone.warning => isDark ? AppBrand.yellow : AppBrand.goldText,
      StatusTone.critical => colors.destructive,
    };
  }
}
