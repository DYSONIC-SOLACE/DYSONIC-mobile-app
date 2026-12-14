import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env.dart';
import '../data/dashboard/api_dashboard_repository.dart';
import '../data/dashboard/dashboard_repository.dart';
import '../data/dashboard/dashboard_snapshot.dart';
import '../data/dashboard/mock_dashboard_repository.dart';
import 'auth_providers.dart';

/// How often the dashboard reloads while it is on screen.
const dashboardRefreshInterval = Duration(seconds: 30);

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  if (Env.useMock) return MockDashboardRepository();
  return ApiDashboardRepository(ref.watch(dioProvider));
});

final dashboardProvider = FutureProvider.autoDispose<DashboardSnapshot>(
  (ref) async {
    // Re-arms itself on every load; the old data stays visible while the
    // new data loads, so nothing flickers.
    final timer = Timer(dashboardRefreshInterval, ref.invalidateSelf);
    ref.onDispose(timer.cancel);

    final result = await ref
        .watch(dashboardRepositoryProvider)
        .fetchDashboard();
    return result.when(
      onSuccess: (snapshot) => snapshot,
      onFailure: (failure) => throw failure,
    );
  },
  // Riverpod 3 retries failed providers by default; show the error instead.
  retry: (_, _) => null,
);
