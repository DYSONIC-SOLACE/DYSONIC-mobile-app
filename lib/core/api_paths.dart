/// Every backend route the app calls. Change them here only.
abstract final class ApiPaths {
  static const signInEmail = '/api/auth/sign-in/email';
  static const signInSocial = '/api/auth/sign-in/social';
  static const signOut = '/api/auth/sign-out';
  static const sendVerificationEmail = '/api/auth/send-verification-email';
  static const resetPassword = '/api/auth/reset-password';
  static const requestOtp = '/api/auth/password-reset/request-otp';
  static const verifyOtp = '/api/auth/password-reset/verify-otp';
  static const signUpEmail = '/api/signup/email';

  static const me = '/api/account/me';
  static const avatar = '/api/account/avatar';
  static const avatars = '/api/account/avatars';
  static const changePassword = '/api/account/password';
  static const verifyPassword = '/api/account/password/verify';
  static const deleteAccount = '/api/account/delete';

  static const dashboard = '/api/dashboard';
  static const status = '/api/status';
  static const device = '/api/device';

  /// A 401 from these doesn't mean the session expired.
  static const keepSessionOn401 = {
    signInEmail,
    signInSocial,
    signOut,
    changePassword,
    verifyPassword,
    deleteAccount,
  };
}