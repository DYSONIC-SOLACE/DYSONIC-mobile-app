import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../widget/app_button.dart';
import '../../../widget/app_password_field.dart';
import '../../auth/widgets/auth_error_alert.dart';
import '../controllers/account_controllers.dart';
import 'enter_password_dialog.dart';

/// Verifies the current password, then asks for a new one. Shows a
/// confirmation once the password is changed.
Future<void> showChangePasswordDialog(BuildContext context) async {
  final currentPassword = await showEnterPasswordDialog(context);
  if (currentPassword == null || !context.mounted) return;

  final changed = await showShadDialog<bool>(
    context: context,
    builder: (_) => NewPasswordDialog(currentPassword: currentPassword),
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

class NewPasswordDialog extends ConsumerStatefulWidget {
  const NewPasswordDialog({super.key, required this.currentPassword});

  /// Already verified; the backend needs it again to make the change.
  final String currentPassword;

  @override
  ConsumerState<NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends ConsumerState<NewPasswordDialog> {
  final _formKey = GlobalKey<ShadFormState>();
  String _newPassword = '';

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    final ok = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(
          currentPassword: widget.currentPassword,
          newPassword: form.value['newPassword'] as String,
        );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  String? _validateNewPassword(String value) {
    if (value == widget.currentPassword) {
      return 'Use a different password from your current one';
    }
    return Validators.newPassword(value);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordControllerProvider);
    final busy = state.isLoading;

    return ShadDialog(
      title: const Text('Create new password'),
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
                  id: 'newPassword',
                  label: 'New password',
                  placeholder: 'At least 8 characters',
                  textInputAction: TextInputAction.next,
                  validator: _validateNewPassword,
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
