import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/session_provider.dart';
import '../screens/account/account_screen.dart';
import '../screens/account/change_password_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/status/status_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/settings/setting_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../widget/app_shell.dart';
import '../data/legal/privacy_content.dart';
import '../data/legal/terms_content.dart';
import '../screens/legal/legal_document_screens.dart';
import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    refreshListenable: refresh,
    redirect: (context, state) {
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
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomeScreen(),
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
        path: AppRoutes.resetPassword,
        builder: (_, state) =>
            ResetPasswordScreen(token: state.uri.queryParameters['token']),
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
