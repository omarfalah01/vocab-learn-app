import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PatternBackground extends StatelessWidget {
  final Widget child;

  const PatternBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Stack + RepaintBoundary isolates the dots into their own layer, so
    // scrolling/animating content never forces the pattern to repaint.
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _DotPatternPainter(
                color: context.appColors.textSecondary.withValues(
                    alpha: context.isDarkMode ? 0.05 : 0.04),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  final Color color;

  _DotPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 18.0;
    const radius = 1.5;

    // A single drawPoints call is far cheaper than thousands of drawCircle calls.
    final paint = Paint()
      ..color = color
      ..strokeWidth = radius * 2
      ..strokeCap = StrokeCap.round;

    final points = <Offset>[
      for (double x = spacing / 2; x < size.width; x += spacing)
        for (double y = spacing / 2; y < size.height; y += spacing)
          Offset(x, y),
    ];
    canvas.drawPoints(ui.PointMode.points, points, paint);
  }

  @override
  bool shouldRepaint(covariant _DotPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
