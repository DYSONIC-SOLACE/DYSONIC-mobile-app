import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env.dart';
import '../data/device/api_device_repository.dart';
import '../data/device/device_info.dart';
import '../data/device/device_repository.dart';
import '../data/device/mock_device_repository.dart';
import 'auth_providers.dart';
import 'session_provider.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  if (Env.useMock) return MockDeviceRepository();
  return ApiDeviceRepository(ref.watch(dioProvider));
});

/// The registered device, or null if there is none.
final deviceInfoProvider = FutureProvider<DeviceInfo?>(
  (ref) async {
    // Load again when a different person signs in.
    ref.watch(sessionProvider.select((session) => session?.user.id));

    final result = await ref.watch(deviceRepositoryProvider).fetchDeviceInfo();
    return result.when(
      onSuccess: (info) => info,
      onFailure: (failure) => throw failure,
    );
  },
  // Riverpod 3 retries failed providers by default; show the error instead.
  retry: (_, _) => null,
);

final hasDeviceProvider = Provider<bool>(
  (ref) => ref.watch(deviceInfoProvider).value != null,
);
