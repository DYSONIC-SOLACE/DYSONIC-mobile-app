import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env.dart';
import '../data/device/device_info.dart';
import '../data/device/device_repository.dart';
import '../data/device/mock_device_repository.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  if (Env.useMock) return MockDeviceRepository();
  throw UnimplementedError('ApiDeviceRepository is not written yet.');
});

final deviceInfoProvider = FutureProvider.autoDispose<DeviceInfo>(
  (ref) async {
    final result = await ref.watch(deviceRepositoryProvider).fetchDeviceInfo();
    return result.when(
      onSuccess: (info) => info,
      onFailure: (failure) => throw failure,
    );
  },
  // Riverpod 3 retries failed providers by default; show the error instead.
  retry: (_, _) => null,
);