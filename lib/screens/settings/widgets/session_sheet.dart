import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../widget/confirm_dialog.dart';
import 'revoke_sessions_dialog.dart';

Future<void> showSessionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const SessionSheet(),
  );
}

class SessionSheet extends StatelessWidget {
  const SessionSheet({super.key});

  Future<void> _revoke(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sign out other devices?',
      description:
          'Every other device signed in to your account will be signed out. '
          'This device stays signed in.',
      confirmLabel: 'Continue',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final revoked = await showRevokeSessionsDialog(context);
    if (revoked != true || !context.mounted) return;

    ShadToaster.of(context).show(
      ShadToast(description: const Text('Other devices were signed out.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Session', style: theme.textTheme.h4),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.logOut, size: 20),
              title: const Text('Revoke sessions'),
              subtitle: const Text('Sign out of all other devices.'),
              trailing: Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: theme.colorScheme.mutedForeground,
              ),
              onTap: () => _revoke(context),
            ),
          ],
        ),
      ),
    );
  }
}
