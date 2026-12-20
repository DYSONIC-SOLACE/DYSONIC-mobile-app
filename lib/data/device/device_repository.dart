import '../../core/util/result.dart';
import 'device_info.dart';

abstract interface class DeviceRepository {
  Future<Result<DeviceInfo>> fetchDeviceInfo();
}