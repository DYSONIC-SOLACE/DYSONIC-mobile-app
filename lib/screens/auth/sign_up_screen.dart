import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../theme/app_brand.dart';
import '../../router/app_routes.dart';
import '../../theme/app_motion.dart';
import '../../widget/app_button.dart';
import 'controllers/sign_up_controller.dart';
import 'controllers/sign_up_flow_controller.dart';
import 'steps/email_step.dart';
import 'steps/name_step.dart';
import 'steps/password_step.dart';
import 'steps/username_step.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_error_alert.dart';
import 'widgets/auth_layout.dart';
import 'widgets/sign_up_stepper.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  bool _resent = false;

  void _back() {
    ref.read(signUpControllerProvider.notifier).clearError();
    ref.read(signUpFlowProvider.notifier).goBack();
  }

  Future<void> _resend(String email) async {
    final ok = await ref
        .read(signUpControllerProvider.notifier)
        .resendVerification(email);
    if (ok && mounted) setState(() => _resent = true);
  }

  Widget _buildStep(SignUpStep step) => switch (step) {
    SignUpStep.name => const NameStep(),
    SignUpStep.email => const EmailStep(),
    SignUpStep.password => const PasswordStep(),
    SignUpStep.username => const UsernameStep(),
  };

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(signUpFlowProvider);
    final state = ref.watch(signUpControllerProvider);
    final theme = ShadTheme.of(context);
    final busy = state.isLoading;

    if (flow.isSubmitted) {
      return AuthLayout(
        child: AuthCard(
          title: 'Check your inbox',
          description: _resent
              ? 'Verification email sent again to ${flow.email}.'
              : 'We sent a verification link to ${flow.email}.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.failure != null) ...[
                AuthErrorAlert(failure: state.failure!),
                const SizedBox(height: 16),
              ],
              AppButton(
                label: 'Resend email',
                variant: AppButtonVariant.outline,
                isLoading: busy,
                onPressed: () => _resend(flow.email),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'Back to log in',
                variant: AppButtonVariant.ghost,
                onPressed: () => context.go(AppRoutes.login),
              ),
            ],
          ),
        ),
      );
    }

    // Back (system or arrow) moves to the previous step before leaving.
    return PopScope(
      canPop: flow.step.isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: AuthLayout(
        onBack: flow.step.isFirst || busy ? null : _back,
        child: AuthCard(
          title: 'Create your Account',
          description: 'Get started with ${AppBrand.name}',
          footer: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Already have an account?', style: theme.textTheme.muted),
              ShadButton.link(
                onPressed: busy ? null : () => context.go(AppRoutes.login),
                child: const Text('Log in'),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SignUpStepper(current: flow.step),
              const SizedBox(height: 32),
              AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: AppMotion.emphasized,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(flow.isBack ? -0.08 : 0.08, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(flow.step),
                  child: _buildStep(flow.step),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
