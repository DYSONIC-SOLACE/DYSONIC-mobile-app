import '../../core/util/result.dart';
import 'device_info.dart';
import 'device_repository.dart';

/// Starts with no device. A restart of the app resets it.
class MockDeviceRepository implements DeviceRepository {
  String? _deviceId;

  /// Debug only. Returns true if a device is now registered.
  bool toggle() {
    _deviceId = _deviceId == null ? 'MOCK-DEVICE' : null;
    return _deviceId != null;
  }

  @override
  Future<Result<DeviceInfo?>> fetchDeviceInfo() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final id = _deviceId;

    return Success(
      id == null
          ? null
          : DeviceInfo(deviceId: id, connection: DeviceConnection.online),
    );
  }

  @override
  Future<Result<void>> registerDevice(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _deviceId = code;
    return const Success(null);
  }
}
