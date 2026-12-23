import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/formatters.dart';
import '../../../data/status/system_status.dart';
import '../../../theme/app_brand.dart';
import 'gradient_progress_bar.dart';

/// "Water level / 780 L / 1,000 L   78% / bar".
class WaterLevelBlock extends StatelessWidget {
  const WaterLevelBlock({super.key, required this.level});

  final TankLevel level;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Water level', style: theme.textTheme.small),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                '${Formatters.liters(level.liters)} / '
                '${Formatters.liters(level.capacityLiters)}',
                style: theme.textTheme.small.copyWith(
                  color: AppBrand.waterDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text('${level.percent}%', style: theme.textTheme.small),
          ],
        ),
        const SizedBox(height: 6),
        GradientProgressBar(
          fraction: level.fraction,
          semanticLabel: 'Water level',
        ),
      ],
    );
  }
}

/// "Salt level   24,573 ppm / bar / Drain Limit 24,000 ppm".
class SaltLevelBlock extends StatelessWidget {
  const SaltLevelBlock({super.key, required this.tank});

  final HeatingTank tank;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Salt level', style: theme.textTheme.small)),
            Text(
              Formatters.ppm(tank.saltPpm),
              style: theme.textTheme.small.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GradientProgressBar(
          fraction: tank.saltFraction,
          colors: const [AppBrand.saltDeep, AppBrand.saltLight],
          semanticLabel: 'Salt level',
        ),
        const SizedBox(height: 6),
        Text(
          'Drain Limit ${Formatters.ppm(tank.saltDrainLimitPpm)}',
          style: theme.textTheme.small,
        ),
      ],
    );
  }
}
