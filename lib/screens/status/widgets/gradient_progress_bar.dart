import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../theme/app_brand.dart';
import '../../../theme/app_motion.dart';

/// Outlined track with a teal gradient fill that animates to [fraction].
class GradientProgressBar extends StatelessWidget {
  const GradientProgressBar({
    super.key,
    required this.fraction,
    this.semanticLabel,
  });

  /// 0.0 to 1.0.
  final double fraction;
  final String? semanticLabel;

  static const double _height = 9;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final radius = BorderRadius.circular(_height);

    return Semantics(
      label: semanticLabel,
      value: '${(fraction * 100).round()}%',
      child: Container(
        height: _height + 2,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: radius,
          border: Border.all(color: colors.border),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: fraction.clamp(0.0, 1.0)),
            duration: AppMotion.medium * 2,
            curve: AppMotion.emphasized,
            builder: (context, value, _) => Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppBrand.waterDeep, AppBrand.waterLight],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
