import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_text_field.dart';
import '../../../widget/sso_button.dart';
import '../controllers/sign_up_controller.dart';
import '../controllers/sign_up_flow_controller.dart';
import '../widgets/or_divider.dart';
import '../widgets/sign_up_step_layout.dart';

class NameStep extends ConsumerStatefulWidget {
  const NameStep({super.key});

  @override
  ConsumerState<NameStep> createState() => _NameStepState();
}

class _NameStepState extends ConsumerState<NameStep> {
  final _formKey = GlobalKey<ShadFormState>();

  void _continue() {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;
    ref
        .read(signUpFlowProvider.notifier)
        .saveName(
          firstName: (form.value['firstName'] as String).trim(),
          lastName: (form.value['lastName'] as String).trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(signUpFlowProvider);
    final state = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);
    final busy = state.isLoading;

    return SignUpStepLayout(
      title: 'What’s your name?',
      description: 'Add your name to personalize your profile.',
      failure: state.failure,
      onContinue: _continue,
      child: ShadForm(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              id: 'firstName',
              label: 'First name',
              placeholder: 'Enter your first name',
              initialValue: draft.firstName,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'First name'),
              enabled: !busy,
            ),
            const SizedBox(height: 16),
            AppTextField(
              id: 'lastName',
              label: 'Last name',
              placeholder: 'Enter your last name',
              initialValue: draft.lastName,
              textInputAction: TextInputAction.done,
              validator: (v) => Validators.required(v, 'Last name'),
              enabled: !busy,
            ),
            const OrDivider(),
            SsoButton.google(
              label: 'Sign up with Google',
              onPressed: busy ? null : controller.signInWithGoogle,
            ),
          ],
        ),
      ),
    );
  }
}
