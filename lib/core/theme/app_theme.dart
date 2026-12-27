import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Minimalist, modern, flat matte charcoal theme for DJNeed.
/// Desaturated palette — zero neon colors, zero glows, zero visual noise.
abstract final class AppTheme {
  static const Color bgScaffold = Color(0xFF0E1013);
  static const Color bgSurface = Color(0xFF13161B);
  static const Color bgCard = Color(0xFF16191F);
  static const Color bgElevated = Color(0xFF1E222A);
  static const Color bgPillActive = Color(0xFF2B313D);
  static const Color border = Color(0xFF272C36);
  static const Color borderSubtle = Color(0xFF222730);

  // Shared geometry tokens for strict 4px symmetry & concentric rounding.
  static const double pagePadding = 16.0;
  static const double sectionGap = 12.0;
  static const double elementGap = 12.0;
  static const double gridGap = 12.0;
  static const double cardPadding = 16.0;
  static const double radiusCard = 20.0;
  static const double radiusControl = 12.0;
  static const double radiusInnerPill = 8.0; // concentric inside radiusControl (12 - 4)
  static const double radiusPill = 999.0;
  static const double controlHeight = 48.0;
  static const double keyButtonHeight = 58.0;
  static const double maxContentWidth = 560.0;

  /// Responsive horizontal padding that clears landscape side notches and
  /// centers content at [maxContentWidth] on tablets / wide screens.
  static EdgeInsets responsiveHorizontalPadding(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final availWidth = MediaQuery.sizeOf(context).width - safe.left - safe.right;
    final side = math.max(pagePadding, (availWidth - maxContentWidth) / 2.0);
    return EdgeInsets.only(
      left: safe.left + side,
      right: safe.right + side,
    );
  }

  /// Scaled tile height for 2×2 grids so tiles stay crisp on tablets and
  /// never overflow vertically on narrow screens or enlarged text scales.
  static double responsiveTileHeight(BuildContext context, {double base = 76.0}) {
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    return (base * scale).clamp(base, base * 1.35);
  }

  // Restrained, desaturated functional colors.
  static const Color accentPrimary = Color(0xFFF2F4F8);
  static const Color accentSlate = Color(0xFF6E8EAE);
  static const Color accentSage = Color(0xFF5C9E7E);
  static const Color accentSand = Color(0xFFC49A5C);
  static const Color accentMutedViolet = Color(0xFF848BB2);
  static const Color accentDanger = Color(0xFFC46565);

  static const Color textPrimary = Color(0xFFF2F4F8);
  static const Color textSecondary = Color(0xFF9AA2B1);
  static const Color textMuted = Color(0xFF636B7A);

  static const TextStyle monoReadout = TextStyle(
    fontFamily: 'monospace',
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: textMuted,
  );

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: accentPrimary,
      onPrimary: bgScaffold,
      secondary: accentSlate,
      onSecondary: bgScaffold,
      error: accentDanger,
      onError: textPrimary,
      surface: bgSurface,
      onSurface: textPrimary,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgScaffold,
      splashColor: Colors.white.withValues(alpha: 0.05),
      highlightColor: Colors.white.withValues(alpha: 0.03),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgElevated,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: textSecondary, width: 1.2),
        ),
        labelStyle: const TextStyle(
          color: textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: const TextStyle(color: textMuted, fontSize: 13),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgPillActive,
        contentTextStyle: const TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }
}
