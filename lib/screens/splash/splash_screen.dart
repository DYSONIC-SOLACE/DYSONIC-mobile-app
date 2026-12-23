import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_assets.dart';
import '../../providers/session_provider.dart';
import '../../router/app_routes.dart';
import '../../theme/app_brand.dart';

/// Opening animation: the S mark glows in, a yellow glow rises from the
/// bottom, then the mark turns into the full SOLACE wordmark.
/// Always white (like the Figma frames), in light or dark mode.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// Total length of the intro.
  static const duration = Duration(milliseconds: 3000);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SplashScreen.duration,
  );

  // Timeline, as fractions of the whole animation (0.0 to 1.0).
  // Tweak the numbers here to retime any step.
  late final Animation<double> _markFade = _phase(0.00, 0.20, Curves.easeOut);
  late final Animation<double> _markScale = _controller.drive(
    Tween<double>(begin: 0.35, end: 1).chain(
      CurveTween(curve: const Interval(0.00, 0.40, curve: Curves.easeOutBack)),
    ),
  );
  late final Animation<double> _glowRise = _phase(
    0.20,
    0.65,
    Curves.easeOutCubic,
  );
  late final Animation<double> _swap = _phase(0.62, 0.85, Curves.easeInOut);

  late final Future<void> _restore;
  bool _started = false;

  Animation<double> _phase(double begin, double end, Curve curve) =>
      _controller.drive(CurveTween(curve: Interval(begin, end, curve: curve)));

  @override
  void initState() {
    super.initState();
    // Loads the saved session while the animation plays.
    _restore = ref.read(sessionProvider.notifier).restore();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1; // Jump to the final frame.
      Future<void>.delayed(const Duration(milliseconds: 800), _finish);
    } else {
      _controller.forward().whenComplete(_finish);
    }
  }

  /// Waits for the session, then the router sends signed-in users to Home.
  Future<void> _finish() async {
    await _restore;
    if (!mounted) return;
    context.go(AppRoutes.welcome);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Semantics(
          label: AppBrand.name,
          image: true,
          excludeSemantics: true,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Yellow glow rising from the bottom edge.
              FadeTransition(
                opacity: _glowRise,
                child: AnimatedBuilder(
                  animation: _glowRise,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(
                      0,
                      (1 - _glowRise.value) * size.height * 0.15,
                    ),
                    child: child,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, 1.1),
                        radius: 1.05,
                        colors: [
                          AppBrand.yellow.withValues(alpha: 0.9),
                          AppBrand.yellow.withValues(alpha: 0.35),
                          AppBrand.yellow.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.5, 1],
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) {
                    final swap = _swap.value;

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // S mark: grows in, then shrinks and fades out.
                        Opacity(
                          opacity: _markFade.value * (1 - swap),
                          child: Transform.scale(
                            scale: _markScale.value * (1 - 0.15 * swap),
                            child: const _MarkWithHalo(),
                          ),
                        ),
                        // Full wordmark: fades in as the mark fades out.
                        Opacity(
                          opacity: swap,
                          child: Transform.scale(
                            scale: 1.08 - 0.08 * swap,
                            child: SvgPicture.asset(
                              AppAssets.logoWordmarkOnLight,
                              width: size.width * 0.55,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The S mark with a soft yellow halo behind it.
class _MarkWithHalo extends StatelessWidget {
  const _MarkWithHalo();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppBrand.yellow.withValues(alpha: 0.45),
                  AppBrand.yellow.withValues(alpha: 0),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          ),
          SvgPicture.asset(AppAssets.logoMark, height: 56),
        ],
      ),
    );
  }
}
