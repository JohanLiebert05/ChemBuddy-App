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

  static final Map<(int, GlassStyle, Brightness, bool, bool, bool), ThemeData>
  _themeCache = {};

  static ThemeData fromAppearance(
    Appearance appearance, {
    bool useGoogleFonts = true,
    Brightness brightness = Brightness.dark,
    bool highContrast = false,
  }) {
    final cacheKey = (
      appearance.seed.toARGB32(),
      appearance.glass,
      brightness,
      useGoogleFonts,
      appearance.liquidGlass,
      highContrast,
    );
    final cached = _themeCache[cacheKey];
    if (cached != null) {
      return cached;
    }
    if (_themeCache.length > 16) {
      _themeCache.clear();
    }
    final baseColors = schemeFor(appearance.seed, brightness);
    final colors = appearance.liquidGlass
        ? _liquidSurfaceScheme(
            baseColors,
            appearance.glass,
            highContrast: highContrast,
          )
        : baseColors;
    final translucent =
        appearance.liquidGlass &&
        !highContrast &&
        appearance.glass != GlassStyle.solid;
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    final glass = GlassTokens.forStyle(
      appearance.glass,
      brightness: brightness,
      liquidGlass: appearance.liquidGlass,
    );
    final fanGlass =
        ThemePalette.isFan(appearance.seed) &&
        appearance.glass != GlassStyle.solid &&
        appearance.liquidGlass;
    final text = AppTypography.buildTextTheme(
      base.textTheme,
      colors,
      useGoogleFonts: useGoogleFonts,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(appearance.liquidGlass ? 26 : 24),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(appearance.liquidGlass ? 20 : 18),
      borderSide: BorderSide(
        color: colors.outlineVariant.withValues(
          alpha: highContrast
              ? .82
              : appearance.liquidGlass
              ? .48
              : .55,
        ),
        width: highContrast ? 1.2 : .8,
      ),
    );
    final glassOpacityScale = appearance.glass == GlassStyle.crystal
        ? .86
        : .92;
    Color surface(Color color, double opacity) => translucent
        ? color.withValues(alpha: (opacity * glassOpacityScale).clamp(.68, .97))
        : color;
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
        backgroundColor: surface(colors.surface, .94),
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
        color: surface(colors.surfaceContainerLow, .92),
        surfaceTintColor: Colors.transparent,
        elevation: appearance.liquidGlass && !highContrast ? 1.2 : 0,
        shadowColor: colors.shadow.withValues(
          alpha: appearance.liquidGlass && !highContrast ? .14 : 0,
        ),
        margin: EdgeInsets.zero,
        shape: shape.copyWith(
          side: BorderSide(
            color: colors.outlineVariant.withValues(
              alpha: highContrast
                  ? .78
                  : appearance.liquidGlass
                  ? .42
                  : .38,
            ),
            width: highContrast ? 1.2 : .8,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface(colors.surfaceContainerLow, .97),
        elevation: 0,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(appearance.liquidGlass ? 30 : 28),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface(colors.surfaceContainerLow, .96),
        modalBackgroundColor: surface(colors.surfaceContainerLow, .96),
        showDragHandle: true,
        dragHandleColor: colors.outlineVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(appearance.liquidGlass ? 32 : 30),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface(colors.surfaceContainer, .86),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(
            color: colors.primary,
            width: highContrast ? 2 : 1.5,
          ),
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
        backgroundColor: surface(colors.surfaceContainer, .90),
        indicatorColor: colors.secondaryContainer,
        elevation: 0,
        height: appearance.liquidGlass ? 74 : 70,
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
        backgroundColor: surface(colors.surfaceContainer, .88),
        selectedColor: colors.secondaryContainer,
        labelStyle: text.labelMedium?.copyWith(color: colors.onSurface),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: BorderSide(
          color: colors.outlineVariant.withValues(
            alpha: highContrast
                ? .78
                : appearance.liquidGlass
                ? .48
                : .45,
          ),
          width: 0.8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(appearance.liquidGlass ? 18 : 14),
        ),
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
        backgroundColor: surface(colors.inverseSurface, .96),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(appearance.liquidGlass ? 20 : 12),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceContainerHighest,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface(colors.surfaceContainerLow, .96),
        elevation: appearance.liquidGlass ? 8 : 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(appearance.liquidGlass ? 22 : 16),
          side: BorderSide(
            color: colors.outlineVariant.withValues(
              alpha: highContrast
                  ? .78
                  : appearance.liquidGlass
                  ? .45
                  : .35,
            ),
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.inverseSurface,
          borderRadius: BorderRadius.circular(appearance.liquidGlass ? 14 : 8),
          border: appearance.liquidGlass
              ? Border.all(color: colors.outlineVariant.withValues(alpha: .42))
              : null,
        ),
        textStyle: text.bodySmall?.copyWith(color: colors.onInverseSurface),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        elevation: appearance.liquidGlass ? 4 : 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(appearance.liquidGlass ? 22 : 16),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              appearance.liquidGlass ? 18 : 12,
            ),
          ),
        ),
      ),
    );
  }

  static ColorScheme _liquidSurfaceScheme(
    ColorScheme colors,
    GlassStyle style, {
    required bool highContrast,
  }) {
    if (highContrast || style == GlassStyle.solid) {
      return colors;
    }
    final baseOpacity = style == GlassStyle.crystal ? .88 : .94;
    Color layer(Color color, double offset) =>
        color.withValues(alpha: (baseOpacity - offset).clamp(.78, .97));
    return colors.copyWith(
      surface: layer(colors.surface, 0),
      surfaceContainerLowest: layer(colors.surfaceContainerLowest, 0),
      surfaceContainerLow: layer(colors.surfaceContainerLow, .015),
      surfaceContainer: layer(colors.surfaceContainer, .03),
      surfaceContainerHigh: layer(colors.surfaceContainerHigh, .045),
      surfaceContainerHighest: layer(colors.surfaceContainerHighest, .06),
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
