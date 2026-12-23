import '../../core/util/result.dart';
import 'device_info.dart';

abstract interface class DeviceRepository {
  /// Success(null) means no device is registered yet.
  Future<Result<DeviceInfo?>> fetchDeviceInfo();

  Future<Result<void>> registerDevice(String code);
}
