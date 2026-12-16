import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_assets.dart';
import '../../../widget/grainy_background.dart';

/// Always-dark scaffold with the wordmark at the top-left, like Welcome.
class ScanScaffold extends StatelessWidget {
  const ScanScaffold({super.key, required this.child});

  final Widget child;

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
                      const SizedBox(height: 32),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SvgPicture.asset(
                          AppAssets.logoWordmarkOnDark,
                          height: 24,
                        ),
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