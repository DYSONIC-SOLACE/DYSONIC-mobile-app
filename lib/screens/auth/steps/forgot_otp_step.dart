import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/failure.dart';
import '../../../core/otp_policy.dart';
import '../../../widget/app_otp_field.dart';
import '../controllers/forgot_password_controller.dart';
import '../controllers/forgot_password_flow_controller.dart';
import '../widgets/sign_up_step_layout.dart';

class ForgotOtpStep extends ConsumerStatefulWidget {
  const ForgotOtpStep({super.key});

  @override
  ConsumerState<ForgotOtpStep> createState() => _ForgotOtpStepState();
}

class _ForgotOtpStepState extends ConsumerState<ForgotOtpStep> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _code.addListener(_rebuild);
    // Deadlines are absolute; the ticker only refreshes what is displayed.
    _ticker = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _rebuild(),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// The field may still be disabled this frame, so refocus after it.
  void _refocus() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _focus.requestFocus();
  });

  Future<void> _verify([String? code]) async {
    final value = code ?? _code.text;
    final challenge = ref.read(forgotPasswordFlowProvider).challenge;
    final controller = ref.read(forgotPasswordControllerProvider.notifier);

    if (value.length != OtpPolicy.length) return;
    if (challenge == null || challenge.isExpiredAt(DateTime.now())) return;
    if (ref.read(forgotPasswordControllerProvider).isLoading) return;

    final ok = await controller.verifyOtp(value);
    if (ok || !mounted) return;
    _code.clear();
    _refocus();
  }

  Future<void> _resend() async {
    final ok = await ref.read(resendOtpControllerProvider.notifier).resend();
    if (!ok || !mounted) return;
    ref.read(forgotPasswordControllerProvider.notifier).clearError();
    _code.clear();
    _refocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;

    final flow = ref.watch(forgotPasswordFlowProvider);
    final verify = ref.watch(forgotPasswordControllerProvider);
    final resend = ref.watch(resendOtpControllerProvider);
    final challenge = flow.challenge;
    if (challenge == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final remaining = challenge.remainingValidity(now);
    final cooldown = challenge.remainingCooldown(now);

    final busy = verify.isLoading || resend.isLoading;
    final expired =
        challenge.isExpiredAt(now) || verify.failure is OtpExpiredFailure;
    final canVerify =
        !busy && !expired && _code.text.length == OtpPolicy.length;
    final canResend = !busy && cooldown == Duration.zero;

    // Expiry has its own inline message, so skip the generic alert for it.
    final failure = verify.failure ?? resend.failure;
    final alert = failure is OtpExpiredFailure ? null : failure;

    return SignUpStepLayout(
      title: 'Enter verification code',
      description:
          'Look into your ${flow.email} account. We sent a '
          '${OtpPolicy.length}-digit code.',
      actionLabel: 'Verify',
      isLoading: verify.isLoading,
      failure: alert,
      onContinue: canVerify ? _verify : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppOtpField(
            controller: _code,
            focusNode: _focus,
            length: OtpPolicy.length,
            hasError: verify.failure != null || expired,
            enabled: !busy,
            onCompleted: _verify,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  expired
                      ? 'Code expired. Request a new one.'
                      : 'Code expires in ${_clock(remaining)}',
                  style: theme.textTheme.small.copyWith(
                    color: expired
                        ? colors.destructive
                        : colors.mutedForeground,
                  ),
                ),
              ),
              ShadButton.link(
                onPressed: canResend ? _resend : null,
                child: Text(
                  cooldown == Duration.zero
                      ? 'Resend code'
                      : 'Resend code in ${_wholeSeconds(cooldown)}s',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static int _wholeSeconds(Duration d) => (d.inMilliseconds / 1000).ceil();

  static String _clock(Duration d) {
    final total = _wholeSeconds(d);
    final seconds = (total % 60).toString().padLeft(2, '0');
    return '${total ~/ 60}:$seconds';
  }
}
