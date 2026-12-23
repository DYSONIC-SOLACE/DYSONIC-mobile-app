enum DeviceConnection { online, offline }

class DeviceInfo {
  const DeviceInfo({required this.deviceId, required this.connection});

  final String deviceId;
  final DeviceConnection connection;
}
