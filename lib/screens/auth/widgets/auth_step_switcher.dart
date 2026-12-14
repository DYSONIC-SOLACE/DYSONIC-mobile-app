import 'package:flutter/material.dart';

import '../../../theme/app_motion.dart';

/// Slides/fades between steps. [stepKey] identifies the current step.
class AuthStepSwitcher extends StatelessWidget {
  const AuthStepSwitcher({
    super.key,
    required this.stepKey,
    required this.isBack,
    required this.child,
  });

  final Object stepKey;
  final bool isBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.medium,
      switchInCurve: AppMotion.emphasized,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(isBack ? -0.08 : 0.08, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(stepKey), child: child),
    );
  }
}
