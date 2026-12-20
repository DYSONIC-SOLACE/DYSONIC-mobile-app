import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_button.dart';
import '../../../widget/app_password_field.dart';
import '../../auth/widgets/auth_error_alert.dart';
import '../controllers/account_controllers.dart';

/// Opens the change-password dialog. Once the password is changed, the
/// dialog closes and a confirmation is shown.
Future<void> showChangePasswordDialog(BuildContext context) async {
  final changed = await showShadDialog<bool>(
    context: context,
    builder: (_) => const ChangePasswordDialog(),
  );
  if (changed != true || !context.mounted) return;

  await showShadDialog<void>(
    context: context,
    builder: (dialogContext) => ShadDialog.alert(
      title: const Text('Password updated'),
      description: const Text(
        'Your password has been changed. You stay signed in on this '
        'device, and other devices were signed out.',
      ),
      actions: [
        AppButton(
          label: 'Done',
          expand: false,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );
}

class ChangePasswordDialog extends ConsumerStatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  ConsumerState<ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<ChangePasswordDialog> {
  final _formKey = GlobalKey<ShadFormState>();
  String _newPassword = '';

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final ok = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(
          currentPassword: form.value['currentPassword'] as String,
          newPassword: form.value['newPassword'] as String,
        );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordControllerProvider);
    final busy = state.isLoading;

    return ShadDialog(
      title: const Text('Change password'),
      description: const Text(
        'You will stay signed in on this device. '
        'Other devices will be signed out.',
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.secondary,
          expand: false,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Update password',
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
                  id: 'currentPassword',
                  label: 'Current password',
                  placeholder: 'Enter your current password',
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'Current password'),
                  enabled: !busy,
                ),
                const SizedBox(height: 16),
                AppPasswordField(
                  id: 'newPassword',
                  label: 'New password',
                  placeholder: 'At least 8 characters',
                  textInputAction: TextInputAction.next,
                  validator: Validators.password,
                  onChanged: (v) => _newPassword = v,
                  enabled: !busy,
                ),
                const SizedBox(height: 16),
                AppPasswordField(
                  id: 'confirmPassword',
                  label: 'Confirm new password',
                  placeholder: 'Re-enter your new password',
                  textInputAction: TextInputAction.done,
                  validator: Validators.confirmPassword(() => _newPassword),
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