import '../../core/util/result.dart';
import 'dashboard_snapshot.dart';

abstract interface class DashboardRepository {
  Future<Result<DashboardSnapshot>> fetchDashboard();
}
