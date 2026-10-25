import 'package:flutter/material.dart';

/// Breakpoints
const double kMobile  = 600;
const double kTablet  = 900;
const double kDesktop = 1200;

extension ResponsiveContext on BuildContext {
  double get screenWidth  => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  bool get isMobile  => screenWidth < kMobile;
  bool get isTablet  => screenWidth >= kMobile && screenWidth < kDesktop;
  bool get isDesktop => screenWidth >= kDesktop;

  /// Horizontal content padding: 16 on mobile, 24 on tablet, auto-centred on desktop
  double get hPadding => isMobile ? 16 : isTablet ? 24 : 32;

  /// Max readable content width (phone frame on wide screens)
  double get contentWidth => isMobile ? screenWidth : kMobile.clamp(0, screenWidth * 0.55);
}

/// Centres content on tablet/desktop in a phone-like column
class ResponsiveScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  const ResponsiveScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      return Scaffold(
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
        backgroundColor: backgroundColor,
      );
    }

    // Tablet / desktop: centre in a phone-width column
    return Scaffold(
      backgroundColor: backgroundColor?.withValues(alpha: 0.6) ?? Colors.grey.shade200,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMobile),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(32),
            clipBehavior: Clip.antiAlias,
            child: Scaffold(
              appBar: appBar,
              body: body,
              bottomNavigationBar: bottomNavigationBar,
              backgroundColor: backgroundColor,
            ),
          ),
        ),
      ),
    );
  }
}
