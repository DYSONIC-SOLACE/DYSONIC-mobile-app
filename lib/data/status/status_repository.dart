import '../../core/util/result.dart';
import 'system_status.dart';

abstract interface class StatusRepository {
  Future<Result<SystemStatus>> fetchStatus();
}
