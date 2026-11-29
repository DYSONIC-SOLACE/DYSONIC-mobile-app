import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_button.dart';
import '../../../widget/app_password_field.dart';
import '../../account/controllers/account_controllers.dart';
import '../../auth/widgets/auth_error_alert.dart';

/// Resolves to true once the other sessions were revoked.
Future<bool?> showRevokeSessionsDialog(BuildContext context) {
  return showShadDialog<bool>(
    context: context,
    builder: (_) => const RevokeSessionsDialog(),
  );
}

class RevokeSessionsDialog extends ConsumerStatefulWidget {
  const RevokeSessionsDialog({super.key});

  @override
  ConsumerState<RevokeSessionsDialog> createState() =>
      _RevokeSessionsDialogState();
}

class _RevokeSessionsDialogState extends ConsumerState<RevokeSessionsDialog> {
  final _formKey = GlobalKey<ShadFormState>();

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final ok = await ref
        .read(revokeSessionsControllerProvider.notifier)
        .submit(form.value['password'] as String);
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(revokeSessionsControllerProvider);
    final busy = state.isLoading;

    return ShadDialog(
      title: const Text('Confirm your password'),
      description: const Text(
        'Enter your account password to sign out your other devices.',
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.ghost,
          expand: false,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Sign out devices',
          expand: false,
          isLoading: busy,
          onPressed: _submit,
        ),
      ],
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
                id: 'password',
                label: 'Password',
                placeholder: 'Enter your password',
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.required(v, 'Password'),
                enabled: !busy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
