import 'package:flutter/foundation.dart';

enum ValveState {
  open('Open'),
  closed('Closed');

  const ValveState(this.label);
  final String label;
}

enum TankCondition {
  normal('Normal'),
  warning('Warning'),
  critical('Critical');

  const TankCondition(this.label);
  final String label;
}

enum CleanWaterState {
  idle('Idle'),
  collecting('Collecting');

  const CleanWaterState(this.label);
  final String label;
}

enum DryingPhase {
  idle('Idle'),
  drying('Drying'),
  done('Done');

  const DryingPhase(this.label);
  final String label;
}

@immutable
class TankLevel {
  const TankLevel({required this.liters, required this.capacityLiters});

  final double liters;
  final double capacityLiters;

  /// 0.0 to 1.0, safe against a zero capacity or an overfull reading.
  double get fraction =>
      capacityLiters <= 0 ? 0 : (liters / capacityLiters).clamp(0.0, 1.0);

  int get percent => (fraction * 100).round();
}

@immutable
class SourceWaterTank {
  const SourceWaterTank({required this.water, required this.refillValve});

  final TankLevel water;
  final ValveState refillValve;
}

@immutable
class HeatingTank {
  const HeatingTank({
    required this.condition,
    required this.water,
    required this.saltPpm,
    required this.saltDrainLimitPpm,
    required this.drainValve,
  });

  final TankCondition condition;
  final TankLevel water;
  final int saltPpm;
  final int saltDrainLimitPpm;
  final ValveState drainValve;

  double get saltFraction => saltDrainLimitPpm <= 0
      ? 0
      : (saltPpm / saltDrainLimitPpm).clamp(0.0, 1.0);
}

@immutable
class SaltDryingTray {
  const SaltDryingTray({
    required this.phase,
    required this.lastDrain,
    required this.incomingSaltPpm,
    required this.dryingElapsed,
  });

  final DryingPhase phase;

  /// null = no drain recorded yet.
  final DateTime? lastDrain;
  final int incomingSaltPpm;
  final Duration dryingElapsed;
}

@immutable
class SystemStatus {
  const SystemStatus({
    required this.sourceTank,
    required this.heatingTank,
    required this.dryingTray,
    required this.desalinatedWater,
    this.cleanWater = CleanWaterState.idle,
  });

  final SourceWaterTank sourceTank;
  final HeatingTank heatingTank;
  final SaltDryingTray dryingTray;
  final TankLevel desalinatedWater;
  final CleanWaterState cleanWater;
}
