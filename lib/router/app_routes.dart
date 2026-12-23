abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  static const home = '/';
  static const status = '/status';
  static const settings = '/settings';

  static const account = '/account';
  static const security = '/security';
  static const preferences = '/preferences';
  static const connection = '/connection';
  static const faqs = '/faqs';
  static const contactSupport = '/contact-support';
  static const scan = '/scan';
  static const scanCamera = '/scan/camera';
  static const terms = '/terms';
  static const privacy = '/privacy';

  static const legalPages = {terms, privacy};
  static const authPages = {welcome, login, signUp, forgotPassword};
}
