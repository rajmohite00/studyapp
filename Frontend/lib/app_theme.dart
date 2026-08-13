import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ── Primary — Purple/Indigo ──────────────────────────────
  static const primary       = Color(0xFF5B4CDB);   // Purple
  static const primaryDark   = Color(0xFF4338CA);   // Deep indigo
  static const primaryLight  = Color(0xFFEDE9FE);   // Soft lavender

  // ── Accents ──────────────────────────────────────────────
  static const accent        = Color(0xFFFF6B35);
  static const accentGreen   = Color(0xFF10B981);
  static const accentOrange  = Color(0xFFF59E0B);
  static const accentBlue    = Color(0xFF0EA5E9);
  static const accentPurple  = Color(0xFF8B5CF6);
  static const accentTeal    = Color(0xFF14B8A6);

  // ── Light Theme Colors ───────────────────────────────────
  static const background    = Color(0xFFF8F8FB);
  static const surface       = Color(0xFFF0EEF8);
  static const card          = Color(0xFFFFFFFF);
  static const divider       = Color(0xFFE8E6F0);
  static const textPrimary   = Color(0xFF1A1730);
  static const textSecondary = Color(0xFF6B6880);
  static const textLight     = Color(0xFFB0AEC0);

  // ── Clean Neutral Dark Palette (Zero Navy/Blue Tint) ─────
  static const darkBg        = Color(0xFF121214);
  static const darkSurface   = Color(0xFF18181B);
  static const darkCard      = Color(0xFF202024);
  static const darkCardBorder= Color(0xFF2C2C32);
  static const darkDivider   = Color(0xFF27272C);
  static const darkTextPrimary   = Color(0xFFF4F4F6);
  static const darkTextSecondary = Color(0xFFA1A1AA);
  static const darkTextLight     = Color(0xFF71717A);

  // ── Gradients ─────────────────────────────────────────────
  static const heroGradient = LinearGradient(
    colors: [Color(0xFF5B4CDB), Color(0xFF7C6FE8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const cardGradientGreen = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const subjectColors = [
    Color(0xFF5B4CDB),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFFF6B35),
    Color(0xFF0EA5E9),
    Color(0xFF8B5CF6),
    Color(0xFF14B8A6),
    Color(0xFFEC4899),
  ];
}

extension ThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.darkBg : AppColors.background;
  Color get cardBg => isDark ? AppColors.darkCard : AppColors.card;
  Color get surfaceBg => isDark ? AppColors.darkSurface : AppColors.surface;
  Color get textPri => isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get textSec => isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get textLt => isDark ? AppColors.darkTextLight : AppColors.textLight;
  Color get divColor => isDark ? AppColors.darkDivider : AppColors.divider;
  Color get borderCol => isDark ? AppColors.darkCardBorder : const Color(0xFFEAE8F4);

  List<BoxShadow> cardShadow({Color? accentColor}) {
    if (isDark) {
      return [
        BoxShadow(
          color: (accentColor ?? Colors.black).withValues(alpha: accentColor != null ? 0.12 : 0.4),
          blurRadius: 10,
          offset: const Offset(0, 3),
        )
      ];
    }
    return [
      BoxShadow(
        color: (accentColor ?? Colors.black).withValues(alpha: accentColor != null ? 0.08 : 0.04),
        blurRadius: 10,
        offset: const Offset(0, 3),
      )
    ];
  }
}

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
          surface: AppColors.card,
        ),
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: GoogleFonts.inter().fontFamily,
        textTheme: GoogleFonts.interTextTheme().apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: AppColors.textPrimary),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
        ),
        dividerColor: AppColors.divider,
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.primary : Colors.transparent),
          side: const BorderSide(color: AppColors.divider, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          surface: AppColors.darkCard,
        ),
        scaffoldBackgroundColor: AppColors.darkBg,
        fontFamily: GoogleFonts.inter().fontFamily,
        textTheme: GoogleFonts.interTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        ).apply(
          bodyColor: AppColors.darkTextPrimary,
          displayColor: AppColors.darkTextPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkSurface,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: AppColors.darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkCardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.darkCardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintStyle: const TextStyle(color: AppColors.darkTextLight, fontSize: 14),
        ),
        dividerColor: AppColors.darkDivider,
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? AppColors.primary : Colors.transparent),
          side: const BorderSide(color: AppColors.darkCardBorder, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      );
}
