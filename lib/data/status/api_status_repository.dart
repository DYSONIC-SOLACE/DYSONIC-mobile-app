import 'package:dio/dio.dart';

import '../../core/api_guard.dart';
import '../../core/api_paths.dart';
import '../../core/failure.dart';
import '../../core/util/json.dart';
import '../../core/util/result.dart';
import 'status_repository.dart';
import 'system_status.dart';

class ApiStatusRepository implements StatusRepository {
  ApiStatusRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<SystemStatus>> fetchStatus() => guardApi(() async {
    final res = await _dio.get<Json>(ApiPaths.status);
    final json = res.data;
    if (json == null) throw const ServerFailure();
    return _parse(json);
  });

  SystemStatus _parse(Json json) {
    final source = json.object('sourceTank');
    final heating = json.object('heatingTank');
    final tray = json.object('dryingTray');

    return SystemStatus(
      sourceTank: SourceWaterTank(
        water: _level(source.object('water')),
        refillValve: source.choice('refillValve', ValveState.values),
      ),
      heatingTank: HeatingTank(
        condition: heating.choice('condition', TankCondition.values),
        water: _level(heating.object('water')),
        saltPpm: heating.number('saltPpm').round(),
        saltDrainLimitPpm: heating.number('saltDrainLimitPpm').round(),
        drainValve: heating.choice('drainValve', ValveState.values),
      ),
      dryingTray: SaltDryingTray(
        phase: tray.choice('phase', DryingPhase.values),
        lastDrain: tray['lastDrain'] == null ? null : tray.date('lastDrain'),
        incomingSaltPpm: tray.number('incomingSaltPpm').round(),
        dryingElapsed: Duration(
          seconds: tray.number('dryingElapsedSeconds').round(),
        ),
      ),
      desalinatedWater: _level(json.object('desalinatedWater')),
      cleanWater: json.choice('cleanWater', CleanWaterState.values),
    );
  }

  TankLevel _level(Json json) => TankLevel(
    liters: json.number('liters'),
    capacityLiters: json.number('capacityLiters'),
  );
}