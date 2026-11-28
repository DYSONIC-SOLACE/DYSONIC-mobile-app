import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_password_field.dart';
import '../controllers/sign_up_flow_controller.dart';
import '../widgets/sign_up_step_layout.dart';

class PasswordStep extends ConsumerStatefulWidget {
  const PasswordStep({super.key});

  @override
  ConsumerState<PasswordStep> createState() => _PasswordStepState();
}

class _PasswordStepState extends ConsumerState<PasswordStep> {
  final _formKey = GlobalKey<ShadFormState>();
  String _password = '';

  void _continue() {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;
    ref
        .read(signUpFlowProvider.notifier)
        .savePassword(form.value['password'] as String);
  }

  @override
  Widget build(BuildContext context) {
    return SignUpStepLayout(
      title: 'Create password',
      description:
          'Use at least 8 characters with an uppercase letter, a lowercase '
          'letter, a number and a special character.',
      onContinue: _continue,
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
            ),
            const SizedBox(height: 16),
            AppPasswordField(
              id: 'confirmPassword',
              label: 'Confirm password',
              placeholder: 'Enter your password',
              textInputAction: TextInputAction.done,
              validator: Validators.confirmPassword(() => _password),
            ),
          ],
        ),
      ),
    );
  }
}
