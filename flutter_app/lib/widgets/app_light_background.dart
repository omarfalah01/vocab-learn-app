import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Two-tone SVG background for light-mode tab screens.
///
/// White top + teal hill arc on bottom (app primary). Full-bleed behind UI.
class AppLightBackground extends StatelessWidget {
  const AppLightBackground({super.key});

  static const _asset = 'assets/backgrounds/torn_split.svg';

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SvgPicture.asset(
        _asset,
        fit: BoxFit.fill,
        alignment: Alignment.center,
      ),
    );
  }
}
