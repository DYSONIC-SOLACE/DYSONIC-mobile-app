import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_button.dart';
import '../../../widget/app_password_field.dart';
import '../../auth/widgets/auth_error_alert.dart';
import '../controllers/account_controllers.dart';

/// Asks for the current password. Returns it once verified, or null if the
/// person cancelled.
Future<String?> showEnterPasswordDialog(BuildContext context) {
  return showShadDialog<String>(
    context: context,
    builder: (_) => const EnterPasswordDialog(),
  );
}

class EnterPasswordDialog extends ConsumerStatefulWidget {
  const EnterPasswordDialog({super.key});

  @override
  ConsumerState<EnterPasswordDialog> createState() =>
      _EnterPasswordDialogState();
}

class _EnterPasswordDialogState extends ConsumerState<EnterPasswordDialog> {
  final _formKey = GlobalKey<ShadFormState>();

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final password = form.value['password'] as String;
    final ok = await ref
        .read(verifyPasswordControllerProvider.notifier)
        .submit(password);
    if (ok && mounted) Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(verifyPasswordControllerProvider);
    final busy = state.isLoading;

    return ShadDialog(
      title: const Text('Verify it’s you'),
      description: const Text('Enter your current password to continue.'),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.secondary,
          expand: false,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Continue',
          expand: false,
          isLoading: busy,
          onPressed: _submit,
        ),
      ],
      child: SingleChildScrollView(
        child: ShadForm(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.failure != null) ...[
                  AuthErrorAlert(failure: state.failure!),
                  const SizedBox(height: 16),
                ],
                AppPasswordField(
                  label: 'Current password',
                  placeholder: 'Enter your current password',
                  textInputAction: TextInputAction.done,
                  validator: (v) => Validators.required(v, 'Current password'),
                  enabled: !busy,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
