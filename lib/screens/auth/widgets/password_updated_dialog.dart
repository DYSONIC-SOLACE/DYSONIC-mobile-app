import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../widget/app_button.dart';

/// Completes when the user taps Back.
Future<void> showPasswordUpdatedDialog(BuildContext context) {
  return showShadDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final theme = ShadTheme.of(dialogContext);

      return ShadDialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Password updated!',
              textAlign: TextAlign.center,
              style: theme.textTheme.h4,
            ),
            const SizedBox(height: 8),
            Text(
              'Your password has been changed.',
              textAlign: TextAlign.center,
              style: theme.textTheme.muted,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Back',
              expand: false,
              height: 40,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      );
    },
  );
}
