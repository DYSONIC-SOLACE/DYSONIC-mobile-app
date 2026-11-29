import '../../data/status/system_status.dart';
import 'widgets/status_tone.dart';

extension ValveStatePresentation on ValveState {
  StatusTone get tone => switch (this) {
    ValveState.open => StatusTone.good,
    ValveState.closed => StatusTone.critical,
  };
}

extension TankConditionPresentation on TankCondition {
  StatusTone get tone => switch (this) {
    TankCondition.normal => StatusTone.good,
    TankCondition.warning => StatusTone.warning,
    TankCondition.critical => StatusTone.critical,
  };
}

extension CleanWaterStatePresentation on CleanWaterState {
  StatusTone get tone => switch (this) {
    CleanWaterState.idle => StatusTone.neutral,
    CleanWaterState.collecting => StatusTone.good,
  };
}

extension DryingPhasePresentation on DryingPhase {
  StatusTone get tone => switch (this) {
    DryingPhase.idle => StatusTone.neutral,
    DryingPhase.drying => StatusTone.info,
    DryingPhase.done => StatusTone.good,
  };
}
