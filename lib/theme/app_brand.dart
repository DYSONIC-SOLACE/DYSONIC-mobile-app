import 'package:flutter/painting.dart';

/// Single source of truth for brand name and raw brand colors.
abstract final class AppBrand {
  // The Figma frames say "SOLACE" but the app is DYSONIC. Change here only.
  static const String name = 'SOLACE';

  static const Color yellow = Color(0xFFEBD036);
  static const Color ink = Color(0xFF1A1A1A);

  /// Darker golds for use on white, where plain yellow has no contrast.
  static const Color goldBorder = Color(0xFFCDB52A);
  static const Color goldRing = Color(0xFFA68F00);
  static const Color goldText = Color(0xFF7A6A00);

  /// Soft tint at the top of gradient screens (e.g. Settings).
  static const Color mist = Color(0xFFDDE3FA);

  /// Water level bars and readouts.
  static const Color waterDeep = Color(0xFF1B8A9A);
  static const Color waterLight = Color(0xFF8ED8E4);

  /// Energy gauge fill and ring.
  static const Color energyStart = Color(0xFFFFD83D);
  static const Color energyEnd = Color(0xFFF59E0B);

  /// Red that stays readable on [yellow] in both light and dark mode.
  static const Color alertOnYellow = Color(0xFFB42318);
    /// Salty water and dried salt in the Status diagram.
  static const Color saltLight = Color(0xFFF3E3A1);
  static const Color saltDeep = Color(0xFFD9A93C);
}
