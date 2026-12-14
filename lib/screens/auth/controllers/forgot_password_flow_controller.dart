import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/auth/otp_challenge.dart';
import '../../../data/auth/password_reset_grant.dart';

enum ForgotPasswordStep {
  email,
  otp,
  newPassword;

  bool get isFirst => index == 0;
}

@immutable
class ForgotPasswordFlowState {
  const ForgotPasswordFlowState({
    this.step = ForgotPasswordStep.email,
    this.isBack = false,
    this.email = '',
    this.challenge,
    this.grant,
  });

  final ForgotPasswordStep step;

  /// True when the last move was backwards (drives the slide direction).
  final bool isBack;

  final String email;

  /// Timing of the most recently issued code.
  final OtpChallenge? challenge;

  /// Set once the code is verified; consumed by the reset call.
  final PasswordResetGrant? grant;

  ForgotPasswordFlowState copyWith({
    ForgotPasswordStep? step,
    bool? isBack,
    String? email,
    OtpChallenge? challenge,
    PasswordResetGrant? grant,
  }) {
    return ForgotPasswordFlowState(
      step: step ?? this.step,
      isBack: isBack ?? this.isBack,
      email: email ?? this.email,
      challenge: challenge ?? this.challenge,
      grant: grant ?? this.grant,
    );
  }
}

class ForgotPasswordFlowController extends Notifier<ForgotPasswordFlowState> {
  @override
  ForgotPasswordFlowState build() => const ForgotPasswordFlowState();

  void otpSent({required String email, required OtpChallenge challenge}) =>
      state = state.copyWith(
        step: ForgotPasswordStep.otp,
        isBack: false,
        email: email,
        challenge: challenge,
      );

  /// Resend: same step, fresh timers.
  void otpResent(OtpChallenge challenge) =>
      state = state.copyWith(challenge: challenge);

  void otpVerified(PasswordResetGrant grant) => state = state.copyWith(
    step: ForgotPasswordStep.newPassword,
    isBack: false,
    grant: grant,
  );

  /// Codes are single-use, so going back never returns to a spent code:
  /// it restarts at the email step (keeping the email) and drops the grant.
  void goBack() {
    if (state.step.isFirst) return;
    state = ForgotPasswordFlowState(email: state.email, isBack: true);
  }
}

final forgotPasswordFlowProvider =
    NotifierProvider.autoDispose<
      ForgotPasswordFlowController,
      ForgotPasswordFlowState
    >(ForgotPasswordFlowController.new);
