import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';
import 'controllers/forgot_password_controller.dart';
import 'controllers/forgot_password_flow_controller.dart';
import 'steps/forgot_email_step.dart';
import 'steps/forgot_new_password_step.dart';
import 'steps/forgot_otp_step.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_step_switcher.dart';

class ForgotPasswordScreen extends ConsumerWidget {
  const ForgotPasswordScreen({super.key});

  Widget _buildStep(ForgotPasswordStep step) => switch (step) {
    ForgotPasswordStep.email => const ForgotEmailStep(),
    ForgotPasswordStep.otp => const ForgotOtpStep(),
    ForgotPasswordStep.newPassword => const ForgotNewPasswordStep(),
  };

  void _back(WidgetRef ref) {
    ref.read(forgotPasswordControllerProvider.notifier).clearError();
    ref.read(forgotPasswordFlowProvider.notifier).goBack();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(forgotPasswordFlowProvider);
    final busy = ref.watch(
      forgotPasswordControllerProvider.select((s) => s.isLoading),
    );

    // Back (system or arrow) moves to the previous step before leaving.
    return PopScope(
      canPop: flow.step.isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) _back(ref);
      },
      child: AuthLayout(
        onBack: flow.step.isFirst || busy ? null : () => _back(ref),
        child: AuthCard(
          title: 'Forgot Password',
          description: 'Recover access to your ${AppBrand.name} account',
          footer: ShadButton.link(
            onPressed: busy ? null : () => context.go(AppRoutes.login),
            child: const Text('Back to log in'),
          ),
          child: AuthStepSwitcher(
            stepKey: flow.step,
            isBack: flow.isBack,
            child: _buildStep(flow.step),
          ),
        ),
      ),
    );
  }
}
