import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/app_assets.dart';
import '../theme/app_brand.dart';
import '../theme/app_typography.dart';

/// Wordmark shown above the auth screens. Follows the theme's foreground
/// color, so it stays readable in both light and dark mode.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 28});

  /// Height of the wordmark. Width follows the image's aspect ratio.
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Semantics(
      label: AppBrand.name,
      image: true,
      excludeSemantics: true,
      child: SvgPicture.asset(
        AppAssets.logoWordmark,
        height: height,
        colorFilter: ColorFilter.mode(colors.foreground, BlendMode.srcIn),
      ),
    );
  }
}

/// Square logo mark used on the welcome screen.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  /// Height of the logo. Width follows the image's aspect ratio.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppBrand.name,
      image: true,
      excludeSemantics: true,
      child: SvgPicture.asset(AppAssets.logoMark, height: size),
    );
  }
}
