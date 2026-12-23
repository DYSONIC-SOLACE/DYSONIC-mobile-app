import 'package:dio/dio.dart';

import '../../core/api_guard.dart';
import '../../core/api_paths.dart';
import '../../core/failure.dart';
import '../../core/util/result.dart';
import 'dashboard_repository.dart';
import 'dashboard_snapshot.dart';

class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository(this._dio);

  final Dio _dio;

  @override
  Future<Result<DashboardSnapshot>> fetchDashboard() => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.dashboard);
    final json = res.data;
    if (json == null) throw const ServerFailure();
    return DashboardSnapshot.fromJson(json);
  });
}
