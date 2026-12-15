import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/util/validators.dart';
import '../../../providers/session_provider.dart';
import '../../../widget/app_button.dart';
import '../../../widget/app_password_field.dart';
import '../../../widget/confirm_dialog.dart';
import '../../auth/widgets/auth_error_alert.dart';
import '../controllers/account_controllers.dart';

/// Step 1: warn. Step 2: ask for the password. Nothing is deleted until the
/// password dialog succeeds.
Future<void> startDeleteAccountFlow(BuildContext context) async {
  final confirmed = await showConfirmDialog(
    context,
    title: 'Delete account?',
    description:
        'Your account will be deleted. You may not access your account again.',
    confirmLabel: 'Delete',
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;

  await showShadDialog<void>(
    context: context,
    builder: (_) => const DeleteAccountPasswordDialog(),
  );
}

class DeleteAccountPasswordDialog extends ConsumerStatefulWidget {
  const DeleteAccountPasswordDialog({super.key});

  @override
  ConsumerState<DeleteAccountPasswordDialog> createState() =>
      _DeleteAccountPasswordDialogState();
}

class _DeleteAccountPasswordDialogState
    extends ConsumerState<DeleteAccountPasswordDialog> {
  final _formKey = GlobalKey<ShadFormState>();

  Future<void> _submit() async {
    final form = _formKey.currentState!;
    if (!form.saveAndValidate()) return;

    // Grab these first: this dialog's own ref stops working once it closes.
    final controller = ref.read(deleteAccountControllerProvider.notifier);
    final session = ref.read(sessionProvider.notifier);

    final ok = await controller.submit(form.value['password'] as String);
    if (!ok || !mounted) return;

    Navigator.of(context).pop();
    // Clears the local session; the router then returns to the Welcome screen.
    await session.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(deleteAccountControllerProvider);
    final colors = ShadTheme.of(context).colorScheme;
    final busy = state.isLoading;

    // While the request runs, the dialog cannot be closed. Closing it early
    // could leave the app signed in to an account that is already deleted.
    return PopScope(
      canPop: !busy,
      child: ShadDialog(
        title: const Text('Confirm your password'),
        description: const Text(
          'Enter your password to permanently delete your account. '
          'This cannot be undone.',
        ),
        actions: [
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.ghost,
            expand: false,
            onPressed: busy ? null : () => Navigator.of(context).pop(),
          ),
          ShadButton.destructive(
            onPressed: busy ? null : _submit,
            child: busy
                ? SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.destructiveForeground,
                    ),
                  )
                : const Text('Delete account'),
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
                  placeholder: 'Enter your password',
                  textInputAction: TextInputAction.done,
                  validator: (v) => Validators.required(v, 'Password'),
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
