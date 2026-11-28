import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Inter for body text, Poppins for headings and actions.
abstract final class AppTypography {
  static ShadTextTheme textTheme() {
    final base = ShadTextTheme.fromGoogleFont(GoogleFonts.inter);
    TextStyle heading(TextStyle style) => GoogleFonts.poppins(textStyle: style);

    return base.copyWith(
      h1Large: heading(base.h1Large),
      h1: heading(base.h1),
      h2: heading(base.h2),
      h3: heading(base.h3),
      h4: heading(base.h4),
    );
  }

  /// Label style for buttons.
  static TextStyle get action =>
      GoogleFonts.poppins(fontWeight: FontWeight.w600);
}
