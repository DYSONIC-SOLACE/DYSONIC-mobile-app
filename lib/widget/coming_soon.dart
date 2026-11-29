import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void showComingSoon(BuildContext context) {
  ShadToaster.of(
    context,
  ).show(ShadToast(description: const Text('Coming soon.')));
}
