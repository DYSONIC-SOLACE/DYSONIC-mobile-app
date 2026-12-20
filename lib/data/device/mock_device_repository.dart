import '../../core/util/result.dart';
import 'device_info.dart';
import 'device_repository.dart';

class MockDeviceRepository implements DeviceRepository {
  @override
  Future<Result<DeviceInfo>> fetchDeviceInfo() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    return const Success(
      DeviceInfo(
        deviceId: 'SLC-8F3A21',
        connection: DeviceConnection.online,
      ),
    );
  }
}