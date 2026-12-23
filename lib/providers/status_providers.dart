import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env.dart';
import '../data/status/api_status_repository.dart';
import '../data/status/mock_status_repository.dart';
import '../data/status/status_repository.dart';
import '../data/status/system_status.dart';
import 'auth_providers.dart';

final statusRepositoryProvider = Provider<StatusRepository>((ref) {
  if (Env.useMock) return MockStatusRepository();
  return ApiStatusRepository(ref.watch(dioProvider));
});

final systemStatusProvider = FutureProvider.autoDispose<SystemStatus>(
  (ref) async {
    final result = await ref.watch(statusRepositoryProvider).fetchStatus();
    return result.when(
      onSuccess: (status) => status,
      onFailure: (failure) => throw failure,
    );
  },
  // Riverpod 3 retries failed providers by default; show the error instead.
  retry: (_, _) => null,
);
