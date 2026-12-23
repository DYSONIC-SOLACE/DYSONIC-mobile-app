import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/app_assets.dart';
import '../../../router/app_routes.dart';
import '../../../widget/grainy_background.dart';

/// Always-dark scaffold with a back button and the wordmark on top.
class ScanScaffold extends StatelessWidget {
  const ScanScaffold({super.key, required this.child, this.onBack});

  final Widget child;

  /// Overrides the default back behaviour (previous page, else Home).
  final VoidCallback? onBack;

  static const _orbs = [
    GlowOrb(
      alignment: Alignment(-0.6, -0.8),
      color: Color(0x80807015),
      radius: 0.9,
    ),
    GlowOrb(
      alignment: Alignment(0.2, 0.9),
      color: Color(0x80142347),
      radius: 1.0,
      phase: 0.65,
    ),
  ];

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: GrainyBackground(
          orbs: _orbs,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            color: Colors.white,
                            icon: const Icon(LucideIcons.chevronLeft),
                            onPressed: onBack ?? () => _back(context),
                          ),
                          SvgPicture.asset(
                            AppAssets.logoWordmarkOnDark,
                            height: 24,
                          ),
                        ],
                      ),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
