import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Design tokens ─────────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  static const primary        = Color(0xFF2BAE9E);
  static const primaryLight   = Color(0xFFD4EEE9);
  static const primaryMid     = Color(0xFF8FD4CB);
  static const background     = Color(0xFFF5F8F7);
  static const surface        = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF0F5F4);

  static const textPrimary    = Color(0xFF1A1A1A);
  static const textSecondary  = Color(0xFF777777);
  static const textHint       = Color(0xFFAAAAAA);

  static const kurdish        = primary;

  // Review rating buttons
  static const again          = Color(0xFFF4A89A);
  static const good           = Color(0xFFF5C6A0);
  static const easy           = Color(0xFFA8D8CE);

  static const againText      = Color(0xFFB85448);
  static const goodText       = Color(0xFFB87A44);
  static const easyText       = Color(0xFF3A9688);

  // Level badge colours
  static const a1             = Color(0xFF2BAE9E);
  static const a2             = Color(0xFF5BAE6E);
  static const b1             = Color(0xFF4A90E2);
  static const b2             = Color(0xFF9B59B6);
  static const c1             = Color(0xFFE67E22);
  static const c2             = Color(0xFFE74C3C);

  static const divider        = Color(0xFFEEEEEE);
  static const border         = Color(0xFFE0E8E6);
}

class AppRadius {
  AppRadius._();
  static const double xs   = 8;
  static const double sm   = 12;
  static const double md   = 16;
  static const double lg   = 20;
  static const double xl   = 28;
  static const double pill = 100;
}

class AppSpacing {
  AppSpacing._();
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 16;
  static const double lg  = 24;
  static const double xl  = 32;
  static const double xxl = 48;
}

// ── Theme builder ─────────────────────────────────────────────────────────────

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary:          AppColors.primary,
        onPrimary:        Colors.white,
        secondary:        AppColors.primaryMid,
        onSecondary:      Colors.white,
        surface:          AppColors.surface,
        onSurface:        AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceVariant,
        outline:          AppColors.border,
        outlineVariant:   AppColors.border,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displaySmall:  GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineMedium:GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineSmall: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        titleLarge:    GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        titleMedium:   GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        bodyLarge:     GoogleFonts.inter(fontSize: 15, color: AppColors.textPrimary),
        bodyMedium:    GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
        labelSmall:    GoogleFonts.inter(fontSize: 11, color: AppColors.textHint, letterSpacing: 0.3),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryLight,
        iconTheme: WidgetStateProperty.resolveWith((states) =>
          IconThemeData(color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.textHint)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
          GoogleFonts.inter(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
            color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.textHint,
          )),
        shadowColor: Colors.black12,
        elevation: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariant,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
    );
  }
}

// ── Level colour helper ───────────────────────────────────────────────────────

Color levelColor(String code) => switch (code) {
  'A1' => AppColors.a1,
  'A2' => AppColors.a2,
  'B1' => AppColors.b1,
  'B2' => AppColors.b2,
  'C1' => AppColors.c1,
  'C2' => AppColors.c2,
  _    => AppColors.primary,
};
