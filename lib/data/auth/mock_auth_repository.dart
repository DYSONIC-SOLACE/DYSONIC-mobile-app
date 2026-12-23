import '../../core/failure.dart';
import '../../core/util/result.dart';
import 'auth_repository.dart';
import 'auth_user.dart';
import 'otp_challenge.dart';
import 'password_reset_grant.dart';

class MockAuthRepository implements AuthRepository {
  // Test codes for the forgot-password flow:
  // 123456 = correct, 000000 = expired, anything else = wrong.
  static const _validOtp = '123456';
  static const _expiredOtp = '000000';

  Future<void> _latency() =>
      Future<void>.delayed(const Duration(milliseconds: 800));

  AuthSession _session(String email, {String? name}) => AuthSession(
    user: AuthUser(
      id: 'mock-user',
      email: email,
      name: name,
      role: email.toLowerCase().startsWith('admin')
          ? UserRole.admin
          : UserRole.normal,
      emailVerified: true,
    ),
    accessToken: 'mock-access-token',
  );

  @override
  Future<Result<AuthSession?>> restoreSession() async => const Success(null);

  @override
  Future<Result<AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _latency();
    if (password == 'wrongpass') return const Err(UnauthorizedFailure());
    return Success(_session(email));
  }

  @override
  Future<Result<void>> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) async {
    await _latency();
    return const Success(null);
  }

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _latency();
    return const Success(null);
  }

  @override
  Future<Result<void>> resendVerificationEmail({required String email}) async {
    await _latency();
    return const Success(null);
  }

  @override
  Future<Result<AuthSession>> signInWithGoogle() async {
    await _latency();
    return Success(_session('google.user@example.com', name: 'Google User'));
  }

  @override
  Future<Result<OtpChallenge>> requestPasswordResetOtp({
    required String email,
  }) async {
    await _latency();
    return Success(OtpChallenge.issuedNow());
  }

  @override
  Future<Result<PasswordResetGrant>> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) async {
    await _latency();
    return switch (otp) {
      _validOtp => const Success<PasswordResetGrant>(
        PasswordResetGrant('mock-reset-token'),
      ),
      _expiredOtp => const Err<PasswordResetGrant>(OtpExpiredFailure()),
      _ => const Err<PasswordResetGrant>(
        ValidationFailure('Incorrect code. Try again.'),
      ),
    };
  }

  @override
  Future<Result<void>> signOut() async {
    await _latency();
    return const Success(null);
  }
}
