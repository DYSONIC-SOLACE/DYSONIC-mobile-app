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
  static const status = '/status';
  static const terms = '/terms';
  static const privacy = '/privacy';
  static const legalPages = {terms, privacy};
  static const authPages = {
    welcome,
    login,
    signUp,
    forgotPassword,
    resetPassword,
  };
  static const preferences = '/preferences';
  static const faqs = '/faqs';
  static const splash = '/splash';
  static const contactSupport = '/contact-support';
  static const security = '/security';
  static const notifications = '/notifications';
  static const scan = '/scan';
  static const scanCamera = '/scan/camera';
}