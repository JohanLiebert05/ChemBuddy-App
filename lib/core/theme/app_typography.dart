import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Consistent 4/8dp spacing tokens for ChemBuddy layouts.
class AppSpacing {
  const AppSpacing._();

  /// 4dp — Very tight spacing (inline icon/text gaps, caption spacing).
  static const double xs = 4;

  /// 8dp — Compact spacing (chips, tightly related rows).
  static const double sm = 8;

  /// 12dp — Standard internal spacing (card rows, form fields).
  static const double md = 12;

  /// 16dp — Common content & card padding.
  static const double base = 16;

  /// 20dp — Section separation.
  static const double section = 20;

  /// 24dp — Major section separation.
  static const double major = 24;

  /// 32dp — Large layout separation.
  static const double lg = 32;

  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: base,
  );
  static const EdgeInsets screen = EdgeInsets.fromLTRB(base, md, base, lg);
  static const EdgeInsets card = EdgeInsets.all(base);
  static const EdgeInsets cardCompact = EdgeInsets.all(md);
}

/// Centralized Inter typography scale implementing ChemBuddy's 3-level hierarchy:
/// - Level 1 (Primary): Main titles, key metrics, primary actions.
/// - Level 2 (Secondary): Section headings, card titles, supporting info.
/// - Level 3 (Tertiary): Captions, metadata, timestamps, helper copy.
class AppTypography {
  const AppTypography._();

  static TextTheme buildTextTheme(
    TextTheme base,
    ColorScheme colors, {
    bool useGoogleFonts = true,
  }) {
    final inter = useGoogleFonts ? GoogleFonts.interTextTheme(base) : base;

    return inter.copyWith(
      // Large display / hero numbers (Level 1)
      displaySmall: inter.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.6,
        color: colors.onSurface,
      ),
      // Main screen titles (Level 1 — 25-27sp target)
      headlineLarge: inter.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: colors.onSurface,
      ),
      headlineMedium: inter.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.4,
        color: colors.onSurface,
      ),
      headlineSmall: inter.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.26,
        letterSpacing: -0.3,
        color: colors.onSurface,
      ),
      // Large section headings (Level 2 — 19-20sp target)
      titleLarge: inter.titleLarge?.copyWith(
        fontSize: 19.5,
        fontWeight: FontWeight.w600,
        height: 1.28,
        letterSpacing: -0.25,
        color: colors.onSurface,
      ),
      // Card headings (Level 2 — 16-17sp target)
      titleMedium: inter.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.32,
        letterSpacing: -0.15,
        color: colors.onSurface,
      ),
      // Compact card / list headings
      titleSmall: inter.titleSmall?.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 1.34,
        letterSpacing: -0.05,
        color: colors.onSurface,
      ),
      // Input & prominent body text (15sp)
      bodyLarge: inter.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.48,
        letterSpacing: 0,
        color: colors.onSurface,
      ),
      // Standard body text (14sp)
      bodyMedium: inter.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.46,
        letterSpacing: 0,
        color: colors.onSurface,
      ),
      // Secondary descriptions (Level 3 — 12-13sp target)
      bodySmall: inter.bodySmall?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.42,
        letterSpacing: 0.05,
        color: colors.onSurfaceVariant,
      ),
      // Button & interactive labels (14-15sp target)
      labelLarge: inter.labelLarge?.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 1.24,
        letterSpacing: 0.1,
        color: colors.onSurface,
      ),
      // Navigation & chip labels (12sp)
      labelMedium: inter.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.15,
        color: colors.onSurfaceVariant,
      ),
      // Metadata, timestamps & captions (Level 3 — 11-12sp target)
      labelSmall: inter.labelSmall?.copyWith(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.32,
        letterSpacing: 0.2,
        color: colors.onSurfaceVariant,
      ),
    );
  }

  /// Subtle uppercase section eyebrow (Level 3).
  static TextStyle eyebrow(BuildContext context, {Color? color}) {
    final colors = Theme.of(context).colorScheme;
    return (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
        .copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.85,
          color: color ?? colors.primary,
        );
  }

  /// Primary numerical metric callout (Level 1).
  static TextStyle metric(BuildContext context, {Color? color}) {
    final colors = Theme.of(context).colorScheme;
    return (Theme.of(context).textTheme.headlineMedium ?? const TextStyle())
        .copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1.15,
          letterSpacing: -0.4,
          color: color ?? colors.onSurface,
        );
  }
}
