import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared navigator keys — lesson flows use the root navigator for smoother transitions.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

/// Built once and reused by every transition. Rebuilding a [CurvedAnimation]
/// inside `transitionsBuilder` would allocate — and register a listener on the
/// route animation — on *every* frame of *every* push.
final Animatable<double> _fadeIn = CurveTween(curve: Curves.easeOutCubic);

final Animatable<Offset> _slideUp = Tween<Offset>(
  begin: const Offset(0, 0.035),
  end: Offset.zero,
).chain(CurveTween(curve: Curves.easeOutCubic));

/// Smooth fade + slide used for lesson entry from home.
///
/// The child is wrapped in a [RepaintBoundary] on purpose: it lets
/// `RenderAnimatedOpacity` hand the fade to the compositor as a plain opacity
/// layer instead of doing a full-screen `saveLayer` on every frame, and it
/// keeps the outgoing page's raster cached while the incoming one animates.
CustomTransitionPage<T> smoothLessonPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: RepaintBoundary(child: child),
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: _fadeSlideTransition,
  );
}

/// Fade-only page for auth screens. Cheaper than the platform default
/// (Android's zoom transition rasterizes and scales both pages every frame).
CustomTransitionPage<T> fadePage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: RepaintBoundary(child: child),
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    transitionsBuilder: _fadeTransition,
  );
}

Widget _fadeSlideTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(
    opacity: animation.drive(_fadeIn),
    child: SlideTransition(position: animation.drive(_slideUp), child: child),
  );
}

Widget _fadeTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(opacity: animation.drive(_fadeIn), child: child);
}
