// lib/utils/app_theme.dart
import 'package:flutter/material.dart';

class AppColors {
  // ── Core Brand Colors
  static const Color background    = Color(0xFFFFF1E2); // Warm cream background
  static const Color sos           = Color(0xFFA50000); // Deep red — SOS button & screen
  static const Color cardBox       = Color(0xFFA95252); // Muted rose — feature cards/boxes
  static const Color cardBoxLight  = Color(0xFFF5E0E0); // Light tint of cardBox

  // ── Derived / Supporting
  static const Color primary       = Color(0xFFA50000); // Same as SOS — primary action color
  static const Color primaryLight  = Color(0xFFA95252); //  [Same as cardBox
  static const Color primaryLighter= Color(0xFFF5E0E0); // Very light rose
  static const Color primarySurface= Color(0xFFFFF1E2); // Same as background

  static const Color accent        = Color(0xFFA95252); // Rose accent
  static const Color accentLight   = Color(0xFFF5E0E0); // Light rose

  static const Color sosLight      = Color(0xFFFFE4E4); // Light red tint for SOS bg
  static const Color sosDark       = Color(0xFF7A0000); // Darker red for pressed state

  // ── Safe / Unsafe Map Zones
  static const Color safe          = Color(0xFF16A34A);
  static const Color unsafe        = Color(0xFFA50000);

  // ── Severity
  static const Color severityLow   = Color(0xFF16A34A);
  static const Color severityMedium= Color(0xFFD97706);
  static const Color severityHigh  = Color(0xFFA50000);

  // ── Neutrals ─────────────────────────────────────────────────────────────
  static const Color white         = Color(0xFFFFFFFF);
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color cardBg        = Color(0xFFFFF8F2); // Warm white card
  static const Color border        = Color(0xFFE8D5C4); // Warm border
  static const Color textPrimary   = Color(0xFF2D1B0E); // Deep warm brown
  static const Color textSecondary = Color(0xFF7A5C47); // Mid warm brown
  static const Color textLight     = Color(0xFFB08C78); // Light warm brown
  static const Color divider       = Color(0xFFF0E0D0); // Warm divider
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sos,
        primary: AppColors.sos,
        secondary: AppColors.cardBox,
        surface: AppColors.surface,
        background: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.sos),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sos,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.sos,
          side: const BorderSide(color: AppColors.sos, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.sos, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.sos),
        ),
        labelStyle:
        const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        hintStyle:
        const TextStyle(color: AppColors.textLight, fontSize: 14),
        prefixIconColor: AppColors.cardBox,
      ),
      cardTheme: CardThemeData (
        elevation: 0,
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.sos;
          return Colors.grey.shade400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.sosLight;
          return Colors.grey.shade200;
        }),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.sosLight,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
                color: AppColors.sos,
                fontSize: 12,
                fontWeight: FontWeight.w600);
          }
          return const TextStyle(
              color: AppColors.textSecondary, fontSize: 12);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.sos);
          }
          return const IconThemeData(color: AppColors.textSecondary);
        }),
      ),
    );
  }
}