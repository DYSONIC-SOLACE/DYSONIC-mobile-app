import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/formatters.dart';
import '../../../data/dashboard/dashboard_snapshot.dart';
import '../../../theme/app_brand.dart';
import '../../../widget/info_tooltip.dart';
import '../../status/widgets/status_tone.dart';
import '../dashboard_presentation.dart';

/// "Buildup risk" card with the "Next drain time" card overlapping its bottom.
class DrainInsightCards extends StatelessWidget {
  const DrainInsightCards({
    super.key,
    required this.risk,
    required this.nextDrain,
  });

  final BuildupRisk risk;
  final DrainWindow? nextDrain;

  /// The front card is this much wider than the one behind it, each side.
  static const double _inset = 4;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final onYellow = risk.needsAttention;

    final surface = onYellow
        ? AppBrand.yellow
        : Color.alphaBlend(
            StatusTone.good.resolve(theme).withValues(alpha: 0.16),
            colors.card,
          );
    final labelColor = onYellow
        ? AppBrand.ink.withValues(alpha: 0.7)
        : colors.mutedForeground;
    final valueColor = onYellow
        ? (risk.tone == StatusTone.critical
              ? AppBrand.alertOnYellow
              : AppBrand.ink)
        : risk.tone.resolve(theme);

    return Stack(
      children: [
        // The yellow card fills the whole stack; the front card hides its
        // bottom edge.
        Positioned.fill(
          left: _inset,
          right: _inset,
          child: Material(
            color: surface,
            elevation: 3,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                _inset + 18,
                12,
                _inset + 12,
                12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Buildup risk',
                        style: theme.textTheme.small.copyWith(
                          color: labelColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      InfoTooltip(
                        message: DashboardCopy.buildupRiskInfo,
                        color: labelColor,
                      ),
                    ],
                  ),
                  Text(
                    risk.label,
                    style: theme.textTheme.h4.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                    ),
                  ),
                ],
              ),
            ),
            _NextDrainCard(window: nextDrain),
          ],
        ),
      ],
    );
  }
}

class _NextDrainCard extends StatelessWidget {
  const _NextDrainCard({required this.window});

  final DrainWindow? window;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final window = this.window;

    return Material(
      color: Color.alphaBlend(
        AppBrand.yellow.withValues(alpha: 0.16),
        colors.card,
      ),
      elevation: 4,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Next drain time',
                  style: theme.textTheme.small.copyWith(
                    color: colors.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const InfoTooltip(message: DashboardCopy.nextDrainInfo),
              ],
            ),
            Text(
              window == null
                  ? 'Not scheduled'
                  : Formatters.timeRange(window.start, window.end),
              style: theme.textTheme.h3.copyWith(
                fontWeight: FontWeight.w700,
                color: window == null
                    ? colors.mutedForeground
                    : colors.destructive,
              ),
            ),
            if (window != null)
              Text(
                '${Formatters.relativeDay(window.start)} · Chamber 2 → 3',
                style: theme.textTheme.small.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
