import 'package:shadcn_ui/shadcn_ui.dart';

import '../../core/util/formatters.dart';
import '../../data/dashboard/dashboard_snapshot.dart';
import '../status/widgets/status_tone.dart';
import 'widgets/metric_card.dart';

/// All user-facing dashboard copy in one place (easy to localize later).
abstract final class DashboardCopy {
  static const buildupRiskInfo =
      'Buildup risk is about the salt concentration in the chamber. '
      'When it gets too high, the system will drain it.';

  static const nextDrainInfo =
      'This predicts when chamber 2 will drain, purging the brine '
      'toward chamber 3.';
}

extension EnergyStatePresentation on EnergyState {
  StatusTone get tone => switch (this) {
    EnergyState.charging => StatusTone.good,
    EnergyState.discharging => StatusTone.warning,
    EnergyState.idle => StatusTone.neutral,
  };
}

extension BuildupRiskPresentation on BuildupRisk {
  StatusTone get tone => switch (this) {
    BuildupRisk.low => StatusTone.good,
    BuildupRisk.moderate => StatusTone.warning,
    BuildupRisk.high || BuildupRisk.drainRecommended => StatusTone.critical,
  };

  /// true = the card uses the brand-yellow "look at this" surface.
  bool get needsAttention => this != BuildupRisk.low;
}

extension DashboardMetrics on DashboardSnapshot {
  /// To add a metric card: add one entry here (and its data to the snapshot).
  List<MetricTileData> toMetricTiles() => [
    MetricTileData(
      icon: LucideIcons.droplet,
      label: 'Water made today',
      value: Formatters.decimal(water.madeTodayLiters, digits: 2),
      unit: 'L',
      caption:
          '${Formatters.decimal(water.litersPerHour, digits: 2)} L per hour',
    ),
    MetricTileData(
      icon: LucideIcons.waves,
      label: 'Salt level',
      value: Formatters.number(salt.ppm),
      caption: 'ppm · ${salt.percentOfLimit}% of limit',
      captionTone: salt.isOverLimit ? StatusTone.critical : null,
    ),
    MetricTileData(
      icon: LucideIcons.thermometer,
      label: 'Water temperature',
      value: Formatters.decimal(temperatureCelsius),
      unit: '°C',
      caption: 'Inside heating tank',
      highlighted: true,
    ),
    MetricTileData(
      icon: LucideIcons.sun,
      label: 'Sunlight',
      value: Formatters.number(sunlightWm2),
      caption: sky == SkyCondition.unknown ? 'W/m²' : 'W/m² · ${sky.label}',
    ),
  ];
}
