import '../../core/util/result.dart';
import 'status_repository.dart';
import 'system_status.dart';

class MockStatusRepository implements StatusRepository {
  @override
  Future<Result<SystemStatus>> fetchStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final now = DateTime.now();

    return Success(
      SystemStatus(
        sourceTank: const SourceWaterTank(
          water: TankLevel(liters: 780, capacityLiters: 1000),
          refillValve: ValveState.closed,
        ),
        heatingTank: const HeatingTank(
          condition: TankCondition.critical,
          water: TankLevel(liters: 560, capacityLiters: 1000),
          saltPpm: 24573,
          saltDrainLimitPpm: 24000,
          cleanWater: CleanWaterState.collecting,
          drainValve: ValveState.closed,
        ),
        dryingTray: SaltDryingTray(
          phase: DryingPhase.drying,
          lastDrain: DateTime(now.year, now.month, now.day, 14, 32),
          incomingSaltPpm: 23870,
          dryingElapsed: const Duration(hours: 6, minutes: 48),
        ),
      ),
    );
  }
}
