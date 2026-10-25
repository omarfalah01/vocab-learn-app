import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Design tokens ─────────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  static const primary        = Color(0xFF2BAE9E);
  static const primaryLight   = Color(0xFFD4EEE9);
  static const primaryMid     = Color(0xFF8FD4CB);
  static const background     = Color(0xFFF3F6F5); // Slightly darker minty-grey
  static const surface        = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF0F5F4);
  /// Top/bottom chrome — warm mint tint, not solid white
  static const barBackground  = Color(0xFFE8F2EF);
  static const barBorder      = Color(0xFFD2E3DE);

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

// ── Theme-aware semantic colors ───────────────────────────────────────────────

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color barBackground;
  final Color barBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color divider;
  final Color border;
  final Color primaryLight;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.barBackground,
    required this.barBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.divider,
    required this.border,
    required this.primaryLight,
  });

  static const light = AppThemeColors(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceVariant: AppColors.surfaceVariant,
    barBackground: AppColors.barBackground,
    barBorder: AppColors.barBorder,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textHint: AppColors.textHint,
    divider: AppColors.divider,
    border: AppColors.border,
    primaryLight: AppColors.primaryLight,
  );

  static const dark = AppThemeColors(
    background: Color(0xFF0F1412),
    surface: Color(0xFF1A2220),
    surfaceVariant: Color(0xFF232B28),
    barBackground: Color(0xFF161D1B),
    barBorder: Color(0xFF2A3532),
    textPrimary: Color(0xFFF0F4F3),
    textSecondary: Color(0xFFA0AEAA),
    textHint: Color(0xFF6B7874),
    divider: Color(0xFF2A3532),
    border: Color(0xFF2E3A37),
    primaryLight: Color(0xFF1A3D38),
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? barBackground,
    Color? barBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? divider,
    Color? border,
    Color? primaryLight,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      barBackground: barBackground ?? this.barBackground,
      barBorder: barBorder ?? this.barBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      divider: divider ?? this.divider,
      border: border ?? this.border,
      primaryLight: primaryLight ?? this.primaryLight,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      barBackground: Color.lerp(barBackground, other.barBackground, t)!,
      barBorder: Color.lerp(barBorder, other.barBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      border: Color.lerp(border, other.border, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeColors get appColors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get tabScaffoldColor => appColors.background;
}

/// Visible selected/filled states in exercises (choice pills, blank slots, etc.).
extension AppThemeSelection on AppThemeColors {
  Color selectedFill(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return AppColors.primary.withValues(alpha: 0.32);
    }
    return primaryLight;
  }

  Color selectedText(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return AppColors.primaryMid;
    }
    return AppColors.primary;
  }
}

// ── Theme builder ─────────────────────────────────────────────────────────────

class AppTheme {
  AppTheme._();

  // Built once, lazily. These were getters, which meant every rebuild of the
  // root widget reassembled a full ThemeData — including a dozen GoogleFonts
  // text-style lookups — and handed MaterialApp a new instance, so nothing
  // downstream could reuse its cached theme-dependent work.
  static final ThemeData light = _build(AppThemeColors.light, Brightness.light);

  static final ThemeData dark = _build(AppThemeColors.dark, Brightness.dark);

  static ThemeData _build(AppThemeColors colors, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);

    return base.copyWith(
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.primaryMid,
        onSecondary: Colors.white,
        error: AppColors.againText,
        onError: Colors.white,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        surfaceContainerHighest: colors.surfaceVariant,
        outline: colors.border,
        outlineVariant: colors.border,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displaySmall: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: colors.textPrimary),
        headlineMedium: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: colors.textPrimary),
        headlineSmall: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: colors.textPrimary),
        titleLarge: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: colors.textPrimary),
        titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: colors.textPrimary),
        bodyLarge: GoogleFonts.inter(fontSize: 15, color: colors.textPrimary),
        bodyMedium: GoogleFonts.inter(fontSize: 13, color: colors.textSecondary),
        labelSmall: GoogleFonts.inter(fontSize: 11, color: colors.textHint, letterSpacing: 0.3),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colors.border, width: 1),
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
          side: BorderSide(color: colors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        labelStyle: TextStyle(color: colors.textSecondary),
        hintStyle: TextStyle(color: colors.textHint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      dividerTheme: DividerThemeData(color: colors.divider, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.barBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: colors.textPrimary),
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.barBackground,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: colors.textHint,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.barBackground,
        indicatorColor: colors.primaryLight,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? AppColors.primary : colors.textHint,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => GoogleFonts.inter(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
              color: states.contains(WidgetState.selected) ? AppColors.primary : colors.textHint,
            )),
        shadowColor: Colors.black26,
        elevation: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceVariant,
        labelStyle: GoogleFonts.inter(fontSize: 12, color: colors.textSecondary),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
    );
  }
}

// ── Level colour helper ───────────────────────────────────────────────────────

/// Distinct colours cycled by level position within any section.
const levelColorPalette = [
  AppColors.a1,
  AppColors.a2,
  AppColors.b1,
  AppColors.b2,
  AppColors.c1,
  AppColors.c2,
  Color(0xFF5C6BC0),
  Color(0xFFEF5350),
  Color(0xFFAB47BC),
  Color(0xFF26A69A),
  Color(0xFFFF7043),
  Color(0xFF7E57C2),
];

Color levelColorForSortOrder(int sortOrder) {
  if (sortOrder <= 0) return AppColors.primary;
  return levelColorPalette[(sortOrder - 1) % levelColorPalette.length];
}

/// CEFR code badge colour (legacy); prefer [levelColorForSortOrder] for path nodes.
Color levelColor(String code) => switch (code) {
  'A1' => AppColors.a1,
  'A2' => AppColors.a2,
  'B1' => AppColors.b1,
  'B2' => AppColors.b2,
  'C1' => AppColors.c1,
  'C2' => AppColors.c2,
  _    => AppColors.primary,
};
