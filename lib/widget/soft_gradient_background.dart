import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/app_brand.dart';

/// Fades from a soft [tint] at the top into the theme background.
/// Wrap a Scaffold that has `backgroundColor: Colors.transparent`.
class SoftGradientBackground extends StatelessWidget {
  const SoftGradientBackground({
    super.key,
    required this.child,
    this.tint = AppBrand.mist,
  });

  final Widget child;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final background = theme.colorScheme.background;
    final isDark = theme.brightness == Brightness.dark;

    // In dark mode the tint is only a faint glow.
    final top = Color.alphaBlend(
      tint.withValues(alpha: isDark ? 0.12 : 1),
      background,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, background],
          stops: const [0, 0.5],
        ),
      ),
      child: child,
    );
  }
}
