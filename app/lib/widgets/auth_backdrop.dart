import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/theme.dart';







class AuthBackdrop extends StatelessWidget {
  final Widget child;
  final double blur;
  final double scale;
  final Alignment alignment;
  final BoxFit fit;
  final String asset;
  final List<Color> scrimColors;
  final bool showRadialGlow;

  const AuthBackdrop({
    super.key,
    required this.child,
    this.blur = 14,
    this.scale = 1.18,
    this.alignment = const Alignment(0.35, -0.1),
    this.fit = BoxFit.cover,
    this.asset = 'assets/images/redcross_building.jpg',
    this.scrimColors = const [
      C.authScrimTop,
      C.authScrimMid,
      C.authScrimBottom,
    ],
    this.showRadialGlow = true,
  });

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [


          ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Transform.scale(
                scale: scale,
                child: Image.asset(
                  asset,
                  fit: fit,
                  filterQuality: FilterQuality.medium,
                  alignment: alignment,
                ),
              ),
            ),
          ),


          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: scrimColors,
              ),
            ),
          ),


          if (showRadialGlow)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 0.25),
                  radius: 0.85,
                  colors: [
                    Color(0x24FFC9B4),
                    Color(0x00FFC9B4),
                  ],
                ),
              ),
            ),

          child,
        ],
      );
}
