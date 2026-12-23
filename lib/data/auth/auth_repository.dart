import '../../core/util/result.dart';
import 'auth_user.dart';
import 'otp_challenge.dart';
import 'password_reset_grant.dart';

abstract interface class AuthRepository {
  /// Success(null) means nobody is signed in.
  Future<Result<AuthSession?>> restoreSession();

  Future<Result<AuthSession>> signInWithEmail({
    required String email,
    required String password,
  });

  /// The backend requires email verification, so no session is returned.
  /// Success means "verification email sent".
  Future<Result<void>> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  });

  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<Result<OtpChallenge>> requestPasswordResetOtp({required String email});

  Future<Result<PasswordResetGrant>> verifyPasswordResetOtp({
    required String email,
    required String otp,
  });

  Future<Result<void>> resendVerificationEmail({required String email});

  Future<Result<AuthSession>> signInWithGoogle();

  Future<Result<void>> signOut();
}
