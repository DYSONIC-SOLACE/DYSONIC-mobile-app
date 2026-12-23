import 'package:dio/dio.dart';

import '../../core/api_guard.dart';
import '../../core/api_paths.dart';
import '../../core/failure.dart';
import '../../core/token_storage.dart';
import '../../core/util/json.dart';
import '../../core/util/result.dart';
import '../../services/google_auth_service.dart';
import 'auth_repository.dart';
import 'auth_user.dart';
import 'otp_challenge.dart';
import 'password_reset_grant.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio, this._tokenStorage, this._google);

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final GoogleAuthService _google;

  @override
  Future<Result<AuthSession?>> restoreSession() => guardApi(() async {
    final token = await _tokenStorage.readAccessToken();
    if (token == null) return null;

    final res = await _dio.get<Json>(ApiPaths.me);
    return AuthSession(user: _parseUser(res.data), accessToken: token);
  });

  @override
  Future<Result<AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) => guardApi(
    () => _createSession(ApiPaths.signInEmail, {
      'email': email,
      'password': password,
    }),
  );

  @override
  Future<Result<AuthSession>> signInWithGoogle() => guardApi(() async {
    final idToken = await _google.getIdToken();
    return _createSession(ApiPaths.signInSocial, {
      'provider': 'google',
      'idToken': {'token': idToken},
    });
  });

  @override
  Future<Result<void>> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) => _post(ApiPaths.signUpEmail, {
    'firstName': firstName,
    'lastName': lastName,
    'username': username,
    'email': email,
    'password': password,
  });

  @override
  Future<Result<OtpChallenge>> requestPasswordResetOtp({
    required String email,
  }) => guardApi(() async {
    final res = await _dio.post<Json>(
      ApiPaths.requestOtp,
      data: {'email': email},
    );
    return OtpChallenge.fromJson(res.data);
  });

  @override
  Future<Result<PasswordResetGrant>> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) => guardApi(() async {
    final res = await _dio.post<Json>(
      ApiPaths.verifyOtp,
      data: {'email': email, 'otp': otp},
    );
    final token = res.data?['token'];
    if (token is! String || token.isEmpty) throw const ServerFailure();
    return PasswordResetGrant(token);
  });

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) => _post(ApiPaths.resetPassword, {
    'token': token,
    'newPassword': newPassword,
  });

  @override
  Future<Result<void>> resendVerificationEmail({required String email}) =>
      _post(ApiPaths.sendVerificationEmail, {'email': email});

  @override
  Future<Result<void>> signOut() async {
    try {
      await _dio.post<void>(ApiPaths.signOut);
    } on DioException catch (_) {}
    await _google.signOut();
    await _tokenStorage.clear();
    return const Success(null);
  }

  /// Shared by email and Google sign-in. The bearer plugin sends the token
  /// in the `set-auth-token` header.
  Future<AuthSession> _createSession(String path, Json data) async {
    final res = await _dio.post<Json>(path, data: data);
    final body = res.data!;

    final token =
        res.headers.value('set-auth-token') ?? body['token'] as String?;
    if (token == null) throw const ServerFailure();

    final user = _parseUser(body.object('user'));
    await _tokenStorage.save(accessToken: token);
    return AuthSession(user: user, accessToken: token);
  }

  AuthUser _parseUser(Json? json) {
    if (json == null) throw const ServerFailure();
    return AuthUser.tryFromJson(json) ?? (throw const ForbiddenFailure());
  }

  Future<Result<void>> _post(String path, Json data) =>
      guardApi(() => _dio.post<void>(path, data: data));
}