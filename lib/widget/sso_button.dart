import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../core/app_assets.dart';
import '../theme/app_typography.dart';

class SsoButton extends StatelessWidget {
  const SsoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.loading = false,
  });

  factory SsoButton.google({
    Key? key,
    String label = 'Continue with Google',
    required VoidCallback? onPressed,
    bool loading = false,
  }) => SsoButton(
    key: key,
    label: label,
    onPressed: onPressed,
    loading: loading,
    leading: SvgPicture.asset(AppAssets.googleLogo, width: 18, height: 18),
  );

  final String label;
  final Widget? leading;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return ShadButton.outline(
      width: double.infinity,
      height: 48,
      enabled: !loading,
      onPressed: onPressed,
      leading: loading
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.foreground,
              ),
            )
          : leading,
      child: Text(label, style: AppTypography.action),
    );
  }
}
