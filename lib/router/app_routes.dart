abstract final class AppRoutes {
  static const home = '/';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const account = '/account';
  static const settings = '/settings';
  static const changePassword = '/account/password';
  static const welcome = '/welcome';
  static const resetPassword = '/reset-password';
  static const dashboard = '/dashboard';
  static const authPages = {welcome, login, signUp, forgotPassword, resetPassword};
}
