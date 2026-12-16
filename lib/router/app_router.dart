import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/session_provider.dart';
import '../screens/scan/scan_qr_screen.dart';
import '../screens/scan/scan_intro_screen.dart';
import '../screens/support/contact_support_screen.dart';
import '../screens/account/account_screen.dart';
import '../screens/account/change_password_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/faq/faq_screen.dart';
import '../screens/status/status_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/settings/preference_screen.dart';
import '../screens/settings/setting_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../widget/app_shell.dart';
import '../data/legal/privacy_content.dart';
import '../data/legal/terms_content.dart';
import '../screens/legal/legal_document_screens.dart';
import '../screens/settings/security_screen.dart';
import 'package:flutter/widgets.dart';
import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      // The splash plays first and then sends the user on by itself.
      if (state.matchedLocation == AppRoutes.splash) return null;
      if (AppRoutes.legalPages.contains(state.matchedLocation)) return null;

      final signedIn = ref.read(sessionProvider) != null;
      final onAuthPage = AppRoutes.authPages.contains(state.matchedLocation);
      if (!signedIn && !onAuthPage) return AppRoutes.welcome;
      if (signedIn && onAuthPage) return AppRoutes.home;
      return null;
    },
    routes: [
      // The tabs. Branch order must match navDestinations.
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.status,
                builder: (_, _) => const StatusScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Full-screen pages (no navbar).
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.security,
        builder: (_, _) => const SecurityScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.scan,
        builder: (_, _) => const ScanIntroScreen(),
        routes: [
          // Resolves to AppRoutes.scanCamera ('/scan/camera').
          GoRoute(path: 'camera', builder: (_, _) => const ScanQrScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.welcome,
        // Fades in so the white splash dissolves into the dark welcome screen.
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          child: const WelcomeScreen(),
        ),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppRoutes.signUp, builder: (_, _) => const SignUpScreen()),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (_, _) => const LegalDocumentScreen(document: termsDocument),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (_, _) => const LegalDocumentScreen(document: privacyDocument),
      ),
      GoRoute(
        path: AppRoutes.preferences,
        builder: (_, _) => const PreferencesScreen(),
      ),
      GoRoute(path: AppRoutes.faqs, builder: (_, _) => const FaqScreen()),
      GoRoute(
        path: AppRoutes.contactSupport,
        builder: (_, _) => const ContactSupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (_, _) => const AccountScreen(),
        routes: [
          // Resolves to AppRoutes.changePassword ('/account/password').
          GoRoute(
            path: 'password',
            builder: (_, _) => const ChangePasswordScreen(),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });

  return router;
});
