import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_palette.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ShadThemeData light(AppPalette palette) =>
      _build(Brightness.light, palette);

  static ShadThemeData dark(AppPalette palette) =>
      _build(Brightness.dark, palette);

  static ShadThemeData _build(Brightness brightness, AppPalette palette) {
    final ShadColorScheme base = brightness == Brightness.dark
        ? const ShadSlateColorScheme.dark()
        : const ShadSlateColorScheme.light();

    final scheme = palette.apply(base, brightness);
    final link = palette.linkColor(scheme, brightness);

    return ShadThemeData(
      brightness: brightness,
      colorScheme: scheme,
      textTheme: AppTypography.textTheme(),
      radius: BorderRadius.circular(16),
      linkButtonTheme: ShadButtonTheme(
        foregroundColor: link,
        hoverForegroundColor: link,
      ),
    );
  }
}
