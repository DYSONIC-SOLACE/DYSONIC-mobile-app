import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child, this.onBack});

  final Widget child;

  /// Shows a back arrow in the top-left corner when provided.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: child,
                ),
              ),
            ),
            if (onBack != null)
              Positioned(
                top: 8,
                left: 8,
                child: ShadIconButton.ghost(
                  icon: const Icon(LucideIcons.chevronLeft),
                  onPressed: onBack,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
