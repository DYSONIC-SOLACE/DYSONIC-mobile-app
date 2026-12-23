import '../../core/failure.dart';
import '../../core/util/result.dart';
import 'auth_repository.dart';
import 'auth_user.dart';
import 'mobile_access_policy.dart';
import 'otp_challenge.dart';
import 'password_reset_grant.dart';

class GuardedAuthRepository implements AuthRepository {
  const GuardedAuthRepository(this._inner);

  final AuthRepository _inner;

  Future<Result<AuthSession>> _enforce(Result<AuthSession> result) async {
    switch (result) {
      case Success<AuthSession>(:final data):
        if (MobileAccessPolicy.isAllowed(data.user)) return result;
        await _inner.signOut();
        return const Err(
          ForbiddenFailure(
            'Admin accounts cannot sign in on the mobile app. '
            'Please use the web dashboard.',
          ),
        );
      case Err<AuthSession>():
        return result;
    }
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    final result = await _inner.restoreSession();
    if (result case Success(
      data: final session?,
    ) when !MobileAccessPolicy.isAllowed(session.user)) {
      await _inner.signOut();
      return const Success(null);
    }
    return result;
  }

  @override
  Future<Result<AuthSession>> signInWithEmail({
    required String email,
    required String password,
  }) async =>
      _enforce(await _inner.signInWithEmail(email: email, password: password));

  @override
  Future<Result<AuthSession>> signInWithGoogle() async =>
      _enforce(await _inner.signInWithGoogle());

  @override
  Future<Result<void>> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) => _inner.signUpWithEmail(
    firstName: firstName,
    lastName: lastName,
    username: username,
    email: email,
    password: password,
  );

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) => _inner.resetPassword(token: token, newPassword: newPassword);

  @override
  Future<Result<void>> resendVerificationEmail({required String email}) =>
      _inner.resendVerificationEmail(email: email);

  @override
  Future<Result<OtpChallenge>> requestPasswordResetOtp({
    required String email,
  }) => _inner.requestPasswordResetOtp(email: email);

  @override
  Future<Result<PasswordResetGrant>> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) => _inner.verifyPasswordResetOtp(email: email, otp: otp);

  @override
  Future<Result<void>> signOut() => _inner.signOut();
}
