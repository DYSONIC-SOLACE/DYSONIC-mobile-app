import 'package:dio/dio.dart';

import 'failure.dart';
import 'util/result.dart';

Failure mapDioError(DioException e) {
  final status = e.response?.statusCode;
  final data = e.response?.data;
  final code = data is Map && data['code'] is String
      ? data['code'] as String
      : null;
  final message = _extractMessage(data);

  if (status == null) return const NetworkFailure();

  switch (status) {
    case 401:
      return const UnauthorizedFailure();
    case 403:
      return switch (code) {
        'EMAIL_NOT_VERIFIED' => const EmailNotVerifiedFailure(),
        'RECENT_SIGN_IN_REQUIRED' =>
          message == null
              ? const RecentSignInRequiredFailure()
              : RecentSignInRequiredFailure(message),
        _ =>
          message == null
              ? const ForbiddenFailure()
              : ForbiddenFailure(message),
      };
    case 404:
      return code == 'USER_NOT_FOUND'
          ? const UnauthorizedFailure()
          : const ServerFailure();
    case 429:
      return message == null
          ? const RateLimitFailure()
          : RateLimitFailure(message);
    case 400:
    case 409:
    case 422:
      return switch (code) {
        'OTP_EXPIRED' =>
          message == null
              ? const OtpExpiredFailure()
              : OtpExpiredFailure(message),
        'INVALID_OTP' => ValidationFailure(
          message ?? 'Incorrect code. Try again.',
        ),
        _ => ValidationFailure(message ?? 'Invalid request.'),
      };
    default:
      return const ServerFailure();
  }
}

/// Reads the first field error from VALIDATION_ERROR, then `message`
/// (Better Auth and route errors), then `error` (auth middleware errors).
String? _extractMessage(Object? data) {
  if (data is! Map) return null;
  final details = data['details'];
  if (details is List && details.isNotEmpty) {
    final first = details.first;
    if (first is Map && first['message'] is String) {
      return first['message'] as String;
    }
  }
  for (final key in const ['message', 'error']) {
    final value = data[key];
    if (value is String) return value;
  }
  return null;
}

/// Runs [call] and converts any thrown error into an [Err].
Future<Result<T>> guardApi<T>(Future<T> Function() call) async {
  try {
    return Success(await call());
  } on DioException catch (e) {
    return Err(mapDioError(e));
  } on Failure catch (f) {
    return Err(f);
  } catch (_) {
    return const Err(ServerFailure());
  }
}
