import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/otp_policy.dart';
import '../../../core/util/validators.dart';
import '../../../widget/app_text_field.dart';
import '../controllers/forgot_password_controller.dart';
import '../controllers/forgot_password_flow_controller.dart';
import '../widgets/sign_up_step_layout.dart';

class ForgotEmailStep extends ConsumerStatefulWidget {
  const ForgotEmailStep({super.key});

  @override
  ConsumerState<ForgotEmailStep> createState() => _ForgotEmailStepState();
}

class _ForgotEmailStepState extends ConsumerState<ForgotEmailStep> {
  final _formKey = GlobalKey<ShadFormState>();

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;
    await ref
        .read(forgotPasswordControllerProvider.notifier)
        .requestOtp((form.value['email'] as String).trim());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(forgotPasswordControllerProvider);
    final email = ref.watch(forgotPasswordFlowProvider.select((s) => s.email));

    return SignUpStepLayout(
      title: 'Forgot password?',
      description:
          "Enter the email linked to your account and we'll send you a "
          '${OtpPolicy.length}-digit code.',
      actionLabel: 'Send code',
      isLoading: state.isLoading,
      failure: state.failure,
      onContinue: _submit,
      child: ShadForm(
        key: _formKey,
        child: AppTextField(
          id: 'email',
          label: 'Email',
          placeholder: 'Enter your email',
          initialValue: email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          validator: Validators.email,
          enabled: !state.isLoading,
        ),
      ),
    );
  }
}
