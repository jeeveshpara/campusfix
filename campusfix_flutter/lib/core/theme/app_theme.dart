// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'design_tokens.dart';

/// Material 3 CampusFix SaaS theme (Indigo/Blue primary, Cyan secondary)
/// backed by offline-bundled Inter typography.
abstract final class AppTheme {
  static const Color seedColor = Color(0xFF4338CA); // Indigo 700
  static const Color primaryBlue = Color(0xFF2563EB); // Blue 600
  static const Color secondaryCyan = Color(0xFF0891B2); // Cyan 600
  static const Color secondaryCyanDark = Color(0xFF22D3EE); // Cyan 400

  static const double maxContentWidth = 1200;
  static const double compactBreakpoint = 720;
  static const double desktopSidebarBreakpoint = 980;
  static const double dataTableBreakpoint = 900;

  /// Disables runtime HTTP fetching so Inter loads deterministically from
  /// `assets/google_fonts/` without requiring an internet connection.
  static void configureFonts() {
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  static Color? parseHexColor(String? hex) {
    if (hex == null) return null;
    final clean = hex.trim();
    if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(clean)) return null;
    return Color(int.parse('FF${clean.substring(1)}', radix: 16));
  }

  static ThemeData light({Color? seedColorOverride}) =>
      _build(Brightness.light, seedColorOverride: seedColorOverride);

  static ThemeData dark({Color? seedColorOverride}) =>
      _build(Brightness.dark, seedColorOverride: seedColorOverride);

  static ThemeData _build(Brightness brightness, {Color? seedColorOverride}) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColorOverride ?? seedColor,
      secondary: isDark ? secondaryCyanDark : secondaryCyan,
      brightness: brightness,
      surface: isDark ? const Color(0xFF1E293B) : Colors.white,
    );

    final scaffoldBg = isDark
        ? const Color(0xFF0B1120)
        : const Color(0xFFF1F5F9);
    final borderColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final textTheme = _buildInterTextTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: isDark ? 0 : 0.8,
        shadowColor: const Color(0x140F172A),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          side: BorderSide(color: borderColor),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: BorderSide(color: borderColor),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: 6,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(
          isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        ),
        headingTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurfaceVariant,
        ),
        dataTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurface,
        ),
        dividerThickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        space: 1,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }

  /// Explicitly maps every Material 3 text style to one of the four bundled
  /// Inter weights (`w400`, `w500`, `w600`, `w700`) so zero unbundled variants
  /// are ever requested offline.
  static TextTheme _buildInterTextTheme(ColorScheme scheme) {
    final onSurface = scheme.onSurface;
    final onVariant = scheme.onSurfaceVariant;

    TextStyle inter({
      required double size,
      required FontWeight weight,
      required double height,
      double letterSpacing = 0,
      Color? color,
    }) {
      return GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        fontStyle: FontStyle.normal,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? onSurface,
      ).copyWith(
        fontFamilyFallback: const ['Roboto', 'Arial', 'sans-serif'],
      );
    }

    return TextTheme(
      displaySmall: inter(
        size: 32,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
      ),
      headlineMedium: inter(
        size: 26,
        weight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
      ),
      headlineSmall: inter(
        size: 22,
        weight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.3,
      ),
      titleLarge: inter(
        size: 18,
        weight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.2,
      ),
      titleMedium: inter(
        size: 16,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      titleSmall: inter(
        size: 14,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      bodyLarge: inter(
        size: 15,
        weight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: inter(
        size: 14,
        weight: FontWeight.w400,
        height: 1.5,
        color: onVariant,
      ),
      bodySmall: inter(
        size: 12,
        weight: FontWeight.w400,
        height: 1.45,
        color: onVariant,
      ),
      labelLarge: inter(
        size: 14,
        weight: FontWeight.w600,
        height: 1.3,
      ),
      labelMedium: inter(
        size: 12,
        weight: FontWeight.w500,
        height: 1.3,
      ),
      labelSmall: inter(
        size: 11,
        weight: FontWeight.w500,
        height: 1.3,
        color: onVariant,
      ),
    );
  }
}
