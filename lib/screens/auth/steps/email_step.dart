import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_text_field.dart';
import '../controllers/sign_up_flow_controller.dart';
import '../widgets/sign_up_step_layout.dart';

class EmailStep extends ConsumerStatefulWidget {
  const EmailStep({super.key});

  @override
  ConsumerState<EmailStep> createState() => _EmailStepState();
}

class _EmailStepState extends ConsumerState<EmailStep> {
  final _formKey = GlobalKey<ShadFormState>();

  void _continue() {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    ref
        .read(signUpFlowProvider.notifier)
        .saveEmail((form.value['email'] as String).trim());
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(signUpFlowProvider);

    return SignUpStepLayout(
      title: 'Email',
      description: 'Enter your email address.',
      onContinue: _continue,
      child: ShadForm(
        key: _formKey,
        child: AppTextField(
          id: 'email',
          label: 'Email',
          placeholder: 'Enter your email',
          initialValue: draft.email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          validator: Validators.email,
        ),
      ),
    );
  }
}
