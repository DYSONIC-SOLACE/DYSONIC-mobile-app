import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../router/app_routes.dart';

import '../../widget/app_button.dart';
import '../../widget/brand_logo.dart';
import '../../widget/grainy_background.dart';
import '../../widget/staggered_entrance.dart';

/// First screen for signed-out users. Always dark, in light or dark mode.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const _orbs = [
    // Olive-yellow glow, top.
    GlowOrb(
      alignment: Alignment(-0.6, -0.8),
      color: Color(0x80807015),
      radius: 0.9,
    ),
    GlowOrb(
      alignment: Alignment(0.9, -0.1),
      color: Color(0x59655A12),
      radius: 0.7,
      phase: 0.35,
    ),
    // Deep blue glow, bottom.
    GlowOrb(
      alignment: Alignment(0.2, 0.9),
      color: Color(0x80142347),
      radius: 1.0,
      phase: 0.65,
    ),
  ];

  static const _offset = Offset(0, 16);

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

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
                      const Spacer(flex: 5),
                      const StaggeredEntrance(
                        index: 0,
                        offset: _offset,
                        child: Center(child: BrandMark()),
                      ),
                      const SizedBox(height: 48),
                      StaggeredEntrance(
                        index: 1,
                        offset: _offset,
                        child: Text(
                          'Smarter Water, Every Day',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.h3.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      StaggeredEntrance(
                        index: 2,
                        offset: _offset,
                        child: Text(
                          'Track every drop, watch the salt stop, and keep '
                          'clean water on top.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.small.copyWith(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                      const Spacer(flex: 6),
                      StaggeredEntrance(
                        index: 3,
                        offset: _offset,
                        child: AppButton(
                          label: 'Create Account',
                          onPressed: () => context.go(AppRoutes.signUp),
                        ),
                      ),
                      const SizedBox(height: 12),
                      StaggeredEntrance(
                        index: 4,
                        offset: _offset,
                        child: AppButton(
                          label: 'Sign in',
                          variant: AppButtonVariant.inverse,
                          onPressed: () => context.go(AppRoutes.login),
                        ),
                      ),
                      const SizedBox(height: 24),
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
