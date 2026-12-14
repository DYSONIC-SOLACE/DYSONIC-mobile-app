import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/failure.dart';
import '../../../core/util/result.dart';
import '../../../data/auth/otp_challenge.dart';
import '../../../data/auth/password_reset_grant.dart';
import '../../../providers/auth_providers.dart';
import 'auth_form_controller.dart';
import 'forgot_password_flow_controller.dart';

/// Async actions of the flow. Results are pushed into the flow controller.
class ForgotPasswordController extends AuthFormController {
  Future<bool> requestOtp(String email) => runAction<OtpChallenge>(
    () =>
        ref.read(authRepositoryProvider).requestPasswordResetOtp(email: email),
    onSuccess: (challenge) => ref
        .read(forgotPasswordFlowProvider.notifier)
        .otpSent(email: email, challenge: challenge),
  );

  Future<bool> verifyOtp(String otp) => runAction<PasswordResetGrant>(
    () => ref
        .read(authRepositoryProvider)
        .verifyPasswordResetOtp(
          email: ref.read(forgotPasswordFlowProvider).email,
          otp: otp,
        ),
    onSuccess: ref.read(forgotPasswordFlowProvider.notifier).otpVerified,
  );

  Future<bool> resetPassword(String newPassword) => runAction<void>(() async {
    final grant = ref.read(forgotPasswordFlowProvider).grant;
    if (grant == null) {
      return const Err<void>(
        UnauthorizedFailure('Verification expired. Please start over.'),
      );
    }
    return ref
        .read(authRepositoryProvider)
        .resetPassword(token: grant.token, newPassword: newPassword);
  });

  void clearError() => state = const AuthFormState();
}

/// Separate state so "Resend" doesn't show a spinner on the Verify button.
class ResendOtpController extends AuthFormController {
  Future<bool> resend() => runAction<OtpChallenge>(
    () => ref
        .read(authRepositoryProvider)
        .requestPasswordResetOtp(
          email: ref.read(forgotPasswordFlowProvider).email,
        ),
    onSuccess: ref.read(forgotPasswordFlowProvider.notifier).otpResent,
  );
}

final forgotPasswordControllerProvider =
    NotifierProvider.autoDispose<ForgotPasswordController, AuthFormState>(
      ForgotPasswordController.new,
    );

final resendOtpControllerProvider =
    NotifierProvider.autoDispose<ResendOtpController, AuthFormState>(
      ResendOtpController.new,
    );
