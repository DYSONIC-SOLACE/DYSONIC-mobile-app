import '../../core/util/result.dart';
import 'dashboard_repository.dart';
import 'dashboard_snapshot.dart';

class MockDashboardRepository implements DashboardRepository {
  @override
  Future<Result<DashboardSnapshot>> fetchDashboard() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final now = DateTime.now();

    return Success(
      DashboardSnapshot(
        energy: const EnergyReading(
          percent: 85,
          volts: 12.6,
          state: EnergyState.charging,
        ),
        water: const WaterProduction(
          madeTodayLiters: 3.84,
          litersPerHour: 0.52,
        ),
        salt: const SaltReading(ppm: 24407, limitPpm: 24000),
        temperatureCelsius: 74.2,
        sunlightWm2: 847,
        sky: SkyCondition.clear,
        buildupRisk: BuildupRisk.drainRecommended,
        nextDrain: DrainWindow(
          start: DateTime(now.year, now.month, now.day, 16, 10),
          end: DateTime(now.year, now.month, now.day, 16, 40),
        ),
        updatedAt: now,
      ),
    );
  }
}
