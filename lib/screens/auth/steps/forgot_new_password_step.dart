import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../router/app_routes.dart';
import '../../../widget/app_password_field.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/password_updated_dialog.dart';
import '../widgets/sign_up_step_layout.dart';

class ForgotNewPasswordStep extends ConsumerStatefulWidget {
  const ForgotNewPasswordStep({super.key});

  @override
  ConsumerState<ForgotNewPasswordStep> createState() =>
      _ForgotNewPasswordStepState();
}

class _ForgotNewPasswordStepState extends ConsumerState<ForgotNewPasswordStep> {
  final _formKey = GlobalKey<ShadFormState>();
  String _password = '';

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final ok = await ref
        .read(forgotPasswordControllerProvider.notifier)
        .resetPassword(form.value['password'] as String);
    if (!ok || !mounted) return;

    await showPasswordUpdatedDialog(context);
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(forgotPasswordControllerProvider);
    final busy = state.isLoading;

    return SignUpStepLayout(
      title: 'Create new password',
      description:
          'Use at least 8 characters with an uppercase letter, a lowercase '
          'letter, a number and a special character.',
      actionLabel: 'Verify',
      isLoading: busy,
      failure: state.failure,
      onContinue: _submit,
      child: ShadForm(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPasswordField(
              placeholder: 'Enter your password',
              textInputAction: TextInputAction.next,
              validator: Validators.newPassword,
              onChanged: (v) => _password = v,
              enabled: !busy,
            ),
            const SizedBox(height: 16),
            AppPasswordField(
              id: 'confirmPassword',
              label: 'Confirm password',
              placeholder: 'Enter your password',
              textInputAction: TextInputAction.done,
              validator: Validators.confirmPassword(() => _password),
              enabled: !busy,
            ),
          ],
        ),
      ),
    );
  }
}
