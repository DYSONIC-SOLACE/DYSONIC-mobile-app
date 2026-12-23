import 'package:dio/dio.dart';

import '../../core/api_guard.dart';
import '../../core/api_paths.dart';
import '../../core/util/json.dart';
import '../../core/util/result.dart';
import 'device_info.dart';
import 'device_repository.dart';

class ApiDeviceRepository implements DeviceRepository {
  ApiDeviceRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<DeviceInfo?>> fetchDeviceInfo() => guardApi(() async {
    final res = await _dio.get<Json>(ApiPaths.device);
    if (res.data?['device'] == null) return null;

    final device = res.data!.object('device');
    return DeviceInfo(
      deviceId: device.string('deviceId'),
      connection: device.choice('connection', DeviceConnection.values),
    );
  });

  @override
  Future<Result<void>> registerDevice(String code) => guardApi(
    () => _dio.post<void>(ApiPaths.device, data: {'deviceId': code}),
  );
}