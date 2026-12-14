import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/app_assets.dart';
import '../theme/app_brand.dart';

/// Full wordmark shown above the auth screens. Uses the dark-lettered version
/// in light mode and the light-lettered one in dark mode. The artwork keeps
/// its own colors, so there is no tint.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 28});

  /// Height of the wordmark. Width follows the image's aspect ratio.
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = ShadTheme.of(context).brightness == Brightness.dark;

    return Semantics(
      label: AppBrand.name,
      image: true,
      excludeSemantics: true,
      child: SvgPicture.asset(
        isDark ? AppAssets.logoWordmarkOnDark : AppAssets.logoWordmarkOnLight,
        height: height,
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
