import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'appearance.dart';
import 'app_typography.dart';
import '../widgets/expressive_motion.dart';

class AppTheme {
  static const scrollBehavior = ChemBuddyScrollBehavior();
  static const pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: ExpressivePageTransitionsBuilder(),
      TargetPlatform.iOS: ExpressivePageTransitionsBuilder(),
      TargetPlatform.windows: ExpressivePageTransitionsBuilder(),
      TargetPlatform.macOS: ExpressivePageTransitionsBuilder(),
      TargetPlatform.linux: ExpressivePageTransitionsBuilder(),
    },
  );

  static ThemeData get dark => fromAppearance(const Appearance());

  static ColorScheme schemeFor(Color seed, Brightness brightness) {
    final generated = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: seed == ThemePalette.blancosSeed
          ? DynamicSchemeVariant.monochrome
          : DynamicSchemeVariant.tonalSpot,
    );
    if (ThemePalette.isFan(seed)) {
      return _fanScheme(generated, seed);
    }
    if (brightness == Brightness.dark) {
      return generated.copyWith(
        surface: Color.alphaBlend(
          generated.primary.withValues(alpha: .025),
          const Color(0xFF101114),
        ),
        surfaceContainerLowest: const Color(0xFF0B0C0E),
        surfaceContainerLow: Color.alphaBlend(
          generated.primary.withValues(alpha: .035),
          const Color(0xFF16181D),
        ),
        surfaceContainer: Color.alphaBlend(
          generated.primary.withValues(alpha: .045),
          const Color(0xFF1B1D23),
        ),
        surfaceContainerHigh: Color.alphaBlend(
          generated.primary.withValues(alpha: .055),
          const Color(0xFF22252C),
        ),
        surfaceContainerHighest: Color.alphaBlend(
          generated.primary.withValues(alpha: .07),
          const Color(0xFF2B2E37),
        ),
      );
    }
    return generated.copyWith(
      surface: const Color(0xFFF6F7FB),
      onSurface: const Color(0xFF141820),
      onSurfaceVariant: const Color(0xFF475263),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFFFFFF),
      surfaceContainer: const Color(0xFFEEF1F7),
      surfaceContainerHigh: const Color(0xFFE6EAF2),
      surfaceContainerHighest: const Color(0xFFDCE2EE),
      outline: const Color(0xFF687385),
      outlineVariant: const Color(0xFFD8DEE9),
    );
  }

  static ColorScheme _fanScheme(ColorScheme generated, Color seed) {
    final light = generated.brightness == Brightness.light;
    final neutral = generated.copyWith(
      surface: light ? const Color(0xFFF8F8FA) : const Color(0xFF111113),
      onSurface: light ? const Color(0xFF19191C) : const Color(0xFFF5F5F7),
      onSurfaceVariant: light
          ? const Color(0xFF505055)
          : const Color(0xFFCACACE),
      surfaceContainerLowest: light ? Colors.white : const Color(0xFF0C0C0E),
      surfaceContainerLow: light
          ? const Color(0xFFFDFDFE)
          : const Color(0xFF1A1A1D),
      surfaceContainer: light
          ? const Color(0xFFF0F0F3)
          : const Color(0xFF202023),
      surfaceContainerHigh: light
          ? const Color(0xFFE8E8EC)
          : const Color(0xFF29292D),
      surfaceContainerHighest: light
          ? const Color(0xFFDFDFE4)
          : const Color(0xFF343438),
      outline: light ? const Color(0xFF737378) : const Color(0xFF949499),
      outlineVariant: light ? const Color(0xFFD3D3D9) : const Color(0xFF46464C),
    );
    if (seed == ThemePalette.blancosSeed) {
      return neutral.copyWith(
        primary: light ? const Color(0xFF191919) : const Color(0xFFF5F5F5),
        onPrimary: light ? Colors.white : const Color(0xFF191919),
        primaryContainer: light
            ? const Color(0xFFE2E2E5)
            : const Color(0xFF363639),
        onPrimaryContainer: light
            ? const Color(0xFF191919)
            : const Color(0xFFF5F5F5),
      );
    }
    if (seed == ThemePalette.pellaraSeed) {
      return neutral.copyWith(
        primary: light ? const Color(0xFF705D00) : const Color(0xFFFFE04B),
        onPrimary: light ? Colors.white : const Color(0xFF211C00),
        primaryContainer: light
            ? const Color(0xFFFFE15A)
            : const Color(0xFF4D4100),
        onPrimaryContainer: light
            ? const Color(0xFF292200)
            : const Color(0xFFFFED94),
        secondary: light ? const Color(0xFF494943) : const Color(0xFFD0D0C7),
        onSecondary: light ? Colors.white : const Color(0xFF25251E),
        secondaryContainer: light
            ? const Color(0xFFE5E5DC)
            : const Color(0xFF363630),
        onSecondaryContainer: light
            ? const Color(0xFF20201A)
            : const Color(0xFFE5E5DC),
      );
    }
    if (seed != ThemePalette.rcbSeed) {
      return neutral;
    }
    final gold = ColorScheme.fromSeed(
      seedColor: const Color(0xFFD4AF5A),
      brightness: generated.brightness,
    );
    return neutral.copyWith(
      primary: light ? const Color(0xFFC8102E) : const Color(0xFFFF8A99),
      onPrimary: light ? Colors.white : const Color(0xFF520013),
      primaryContainer: light
          ? const Color(0xFFFFDADD)
          : const Color(0xFF590019),
      onPrimaryContainer: light
          ? const Color(0xFF44000D)
          : const Color(0xFFFFDADD),
      secondary: gold.primary,
      onSecondary: gold.onPrimary,
      secondaryContainer: gold.primaryContainer,
      onSecondaryContainer: gold.onPrimaryContainer,
      tertiary: light ? const Color(0xFF49494F) : const Color(0xFFD4D4DB),
      onTertiary: light ? Colors.white : const Color(0xFF26262C),
      tertiaryContainer: light
          ? const Color(0xFFE4E4EB)
          : const Color(0xFF36363D),
      onTertiaryContainer: light
          ? const Color(0xFF1E1E24)
          : const Color(0xFFE4E4EB),
    );
  }

  static final Map<(int, GlassStyle, Brightness, bool), ThemeData> _themeCache =
      {};

  static ThemeData fromAppearance(
    Appearance appearance, {
    bool useGoogleFonts = true,
    Brightness brightness = Brightness.dark,
  }) {
    final cacheKey = (
      appearance.seed.toARGB32(),
      appearance.glass,
      brightness,
      useGoogleFonts,
    );
    final cached = _themeCache[cacheKey];
    if (cached != null) {
      return cached;
    }
    if (_themeCache.length > 16) {
      _themeCache.clear();
    }
    final colors = schemeFor(appearance.seed, brightness);
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    final glass = GlassTokens.forStyle(
      appearance.glass,
      brightness: brightness,
    );
    final fanGlass =
        ThemePalette.isFan(appearance.seed) &&
        appearance.glass != GlassStyle.solid;
    final text = AppTypography.buildTextTheme(
      base.textTheme,
      colors,
      useGoogleFonts: useGoogleFonts,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: colors.outlineVariant.withValues(alpha: .55),
        width: 0.9,
      ),
    );
    return _themeCache[cacheKey] = base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: text,
      extensions: [
        fanGlass
            ? glass.copyWith(
                opacity:
                    glass.opacity -
                    (brightness == Brightness.light ? .05 : .04),
                blur: (glass.blur + 2).clamp(0, 20).toDouble(),
                glow: glass.glow + .025,
              )
            : glass,
        PrismTokens(ThemePalette.gradientFor(appearance.seed)),
      ],
      pageTransitionsTheme: pageTransitionsTheme,
      splashFactory: kIsWeb
          ? InkRipple.splashFactory
          : InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.base,
        titleTextStyle: text.titleLarge?.copyWith(
          fontSize: 19.5,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(
          side: BorderSide(
            color: colors.outlineVariant.withValues(alpha: .38),
            width: 0.8,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerLow,
        elevation: 0,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        modalBackgroundColor: colors.surfaceContainerLow,
        showDragHandle: true,
        dragHandleColor: colors.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainer,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.4),
        ),
        labelStyle: text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant.withValues(alpha: 0.72),
        ),
        helperStyle: text.labelSmall,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.secondaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colors.onSurface : colors.onSurfaceVariant,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorAnimation: TabIndicatorAnimation.elastic,
        dividerColor: Colors.transparent,
        labelColor: colors.onSecondaryContainer,
        unselectedLabelColor: colors.onSurfaceVariant,
        labelStyle: text.labelLarge?.copyWith(fontSize: 13.5),
        unselectedLabelStyle: text.labelLarge?.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: colors.secondaryContainer,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainer,
        selectedColor: colors.secondaryContainer,
        labelStyle: text.labelMedium?.copyWith(color: colors.onSurface),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: BorderSide(
          color: colors.outlineVariant.withValues(alpha: .45),
          width: 0.8,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: BorderSide(color: colors.outlineVariant, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant.withValues(alpha: .45),
        thickness: 0.6,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.primary,
        textColor: colors.onSurface,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceContainerHighest,
      ),
    );
  }
}

class ChemBuddyScrollBehavior extends MaterialScrollBehavior {
  const ChemBuddyScrollBehavior();
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
