import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_brand.dart';

/// Color palettes the user can choose from. Add a new value and a matching
/// case in [apply] and [linkColor] to support another palette.
enum AppPalette {
  standard('Standard'),
  colorBlindSafe('Color-blind friendly');

  const AppPalette(this.label);

  final String label;

  ShadColorScheme apply(ShadColorScheme base, Brightness brightness) {
    return switch (this) {
      AppPalette.standard => _brand(base, brightness),
      AppPalette.colorBlindSafe => _colorBlindSafe(base, brightness),
    };
  }

  /// Color for text-only buttons. Must stay readable on the background,
  /// which plain brand yellow is not in light mode.
  Color linkColor(ShadColorScheme scheme, Brightness brightness) {
    return switch (this) {
      AppPalette.standard =>
        brightness == Brightness.dark ? AppBrand.yellow : AppBrand.goldText,
      AppPalette.colorBlindSafe => scheme.primary,
    };
  }

  static ShadColorScheme _brand(ShadColorScheme base, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return base.copyWith(
      primary: AppBrand.yellow,
      primaryForeground: AppBrand.ink,
      ring: isDark ? AppBrand.yellow : AppBrand.goldRing,
      input: isDark ? base.input : AppBrand.goldBorder,
    );
  }

  // Okabe-Ito palette: blue and vermillion stay distinct for protanopia,
  // deuteranopia and tritanopia.
  static ShadColorScheme _colorBlindSafe(
    ShadColorScheme base,
    Brightness brightness,
  ) {
    const blue = Color(0xFF0072B2);
    const skyBlue = Color(0xFF56B4E9);
    const vermillion = Color(0xFFD55E00);
    const white = Color(0xFFFFFFFF);
    const nearBlack = Color(0xFF0B0B0B);

    final isDark = brightness == Brightness.dark;
    final primary = isDark ? skyBlue : blue;

    return base.copyWith(
      primary: primary,
      primaryForeground: isDark ? nearBlack : white,
      destructive: vermillion,
      destructiveForeground: white,
      ring: primary,
    );
  }
}
