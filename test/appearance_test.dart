import 'dart:math';

import 'package:chem_buddy/core/theme/app_theme.dart';
import 'package:chem_buddy/core/theme/appearance.dart';
import 'package:chem_buddy/core/widgets/hex_background.dart';
import 'package:chem_buddy/core/widgets/liquid_glass.dart';
import 'package:chem_buddy/presentation/providers/appearance_provider.dart';
import 'package:chem_buddy/presentation/screens/appearance_screen.dart';
import 'package:chem_buddy/presentation/widgets/profile_appearance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ThemeApp extends ConsumerWidget {
  const _ThemeApp({this.scale = 1});
  final double scale;
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    theme: AppTheme.fromAppearance(
      ref.watch(appearanceProvider),
      useGoogleFonts: false,
      brightness: Brightness.light,
    ),
    darkTheme: AppTheme.fromAppearance(
      ref.watch(appearanceProvider),
      useGoogleFonts: false,
      brightness: Brightness.dark,
    ),
    themeMode: ref.watch(appearanceProvider).mode,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const AppearanceScreen(),
  );
}

class _ProfileThemeApp extends ConsumerWidget {
  const _ProfileThemeApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceProvider);
    return MaterialApp(
      theme: AppTheme.fromAppearance(
        appearance,
        useGoogleFonts: false,
        brightness: Brightness.light,
      ),
      home: const Scaffold(
        body: SingleChildScrollView(child: ProfileAppearanceCard()),
      ),
    );
  }
}

double contrast(Color a, Color b) {
  final values = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (values.last + .05) / (values.first + .05);
}

void main() {
  testWidgets(
    'A fan theme applies to the app and Undo restores the previous palette',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [appearanceStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const _ThemeApp(),
        ),
      );
      final before = container.read(appearanceProvider);
      final fan = find.byKey(const ValueKey('fan-theme-RCB'));
      await tester.scrollUntilVisible(fan, 250);
      await tester.tap(fan);
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).seed, ThemePalette.rcbSeed);
      expect(container.read(appearanceProvider).mode, before.mode);
      expect(container.read(appearanceProvider).glass, before.glass);
      await tester.scrollUntilVisible(find.text('Undo'), -250);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).seed, before.seed);
      expect(tester.takeException(), isNull);
    },
  );

  test('Fan collection stays separate and survives saved preferences', () {
    expect(ThemePalette.all, hasLength(12));
    expect(ThemePalette.fanCollection, hasLength(22));
    expect(ThemePalette.fanCollection.take(3).map((p) => p.name), [
      'Blancos',
      'Pellara',
      'RCB',
    ]);
    expect(
      ThemePalette.fanCollection.map((p) => p.name),
      containsAll([
        'BVB Yellow Wall',
        'Kookaburra Willow',
        'India Cricket',
        'Liverpool',
        'Blaugrana',
        'Lakers Showtime',
        'Brazil Canarinho',
        'All Blacks',
        'Skyline Blue',
        'Rossoneri',
        'Black Caps',
        'Samurai Blue',
        'Circuit Jade',
      ]),
    );
    for (final palette in ThemePalette.fanCollection) {
      expect(ThemePalette.all.any((p) => p.seed == palette.seed), isFalse);
      final restored = Appearance.decode(
        palette.seed.toARGB32(),
        GlassStyle.crystal.name,
        ThemeMode.light.name,
      );
      expect(ThemePalette.nameFor(restored.seed), palette.name);
      expect(restored.mode, ThemeMode.light);
      expect(restored.glass, GlassStyle.crystal);
    }
  });

  test('curated and generated palettes retain readable Material roles', () {
    var appearance = const Appearance();
    final random = Random(42);
    final samples = [
      ...ThemePalette.all,
      ...ThemePalette.fanCollection,
      ...ThemePalette.gradientCollection,
    ].map((p) => Appearance(seed: p.seed)).toList();
    for (var i = 0; i < 100; i++) {
      final next = appearance.surprise(random);
      expect(next.seed, isNot(appearance.seed));
      expect(next.glass, appearance.glass);
      samples.add(next);
      appearance = next;
    }
    for (final sample in samples) {
      for (final brightness in Brightness.values) {
        final scheme = AppTheme.schemeFor(sample.seed, brightness);
        expect(
          contrast(scheme.onSurface, scheme.surfaceContainerHigh),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onSurfaceVariant, scheme.surfaceContainerHigh),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onPrimaryContainer, scheme.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });

  test('Liquid Glass card materials retain contrast over the app canvas', () {
    for (final brightness in Brightness.values) {
      final opaqueCanvas = AppTheme.schemeFor(
        ThemePalette.all.first.seed,
        brightness,
      ).surface;
      for (final style in [GlassStyle.soft, GlassStyle.crystal]) {
        final theme = AppTheme.fromAppearance(
          Appearance(glass: style),
          useGoogleFonts: false,
          brightness: brightness,
        );
        final cardSurface = Color.alphaBlend(
          theme.cardTheme.color!,
          opaqueCanvas,
        );
        expect(
          contrast(theme.colorScheme.onSurface, cardSurface),
          greaterThanOrEqualTo(4.5),
          reason: '${style.name} card in ${brightness.name} mode',
        );
      }
    }
  });

  testWidgets('Ambient glass backdrop is absent in Classic mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromAppearance(
          const Appearance(),
          useGoogleFonts: false,
        ),
        home: const HexBackground(child: SizedBox.expand()),
      ),
    );
    expect(
      find.byKey(const ValueKey('liquid-glass-atmosphere')),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromAppearance(
          const Appearance(liquidGlass: false),
          useGoogleFonts: false,
        ),
        home: const HexBackground(child: SizedBox.expand()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('liquid-glass-atmosphere')), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromAppearance(
          const Appearance(),
          useGoogleFonts: false,
          highContrast: true,
        ),
        home: MediaQuery(
          data: const MediaQueryData(highContrast: true),
          child: const HexBackground(child: SizedBox.expand()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('liquid-glass-atmosphere')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test(
    'appearance survives restart and malformed preferences fall back',
    () async {
      SharedPreferences.setMockInitialValues({
        'appearance.v1': ['invalid', 'unknown'],
      });
      final storage = await SharedPreferences.getInstance();
      var container = ProviderContainer(
        overrides: [appearanceStorageProvider.overrideWithValue(storage)],
      );
      expect(container.read(appearanceProvider).glass, GlassStyle.soft);
      final choice = Appearance(
        seed: ThemePalette.all[1].seed,
        glass: GlassStyle.crystal,
        mode: ThemeMode.light,
        liquidGlass: false,
      );
      await container.read(appearanceProvider.notifier).apply(choice);
      container.dispose();
      container = ProviderContainer(
        overrides: [appearanceStorageProvider.overrideWithValue(storage)],
      );
      expect(container.read(appearanceProvider).seed, choice.seed);
      expect(container.read(appearanceProvider).glass, GlassStyle.crystal);
      expect(container.read(appearanceProvider).mode, ThemeMode.light);
      expect(container.read(appearanceProvider).liquidGlass, isFalse);
      container.dispose();
    },
  );

  test('three-field appearance preferences default to Liquid Glass', () async {
    SharedPreferences.setMockInitialValues({
      'appearance.v2': [
        ThemePalette.all.first.seed.toARGB32().toString(),
        GlassStyle.crystal.name,
        ThemeMode.light.name,
      ],
    });
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [appearanceStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    final restored = container.read(appearanceProvider);
    expect(restored.mode, ThemeMode.light);
    expect(restored.glass, GlassStyle.crystal);
    expect(restored.liquidGlass, isTrue);
  });

  test('legacy preferences preserve the existing dark appearance', () async {
    SharedPreferences.setMockInitialValues({
      'appearance.v1': [
        ThemePalette.all.first.seed.toARGB32().toString(),
        'crystal',
      ],
    });
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [appearanceStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    expect(container.read(appearanceProvider).mode, ThemeMode.dark);
    expect(container.read(appearanceProvider).glass, GlassStyle.crystal);
    expect(container.read(appearanceProvider).liquidGlass, isTrue);
  });

  testWidgets('Profile switches between Liquid Glass and standard surfaces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [appearanceStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const _ProfileThemeApp(),
      ),
    );
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      find.byKey(const Key('profile-liquid-glass-option')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('profile-classic-option')), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile-classic-option')));
    await tester.pumpAndSettle();

    expect(container.read(appearanceProvider).liquidGlass, isFalse);
    expect(storage.getStringList('appearance.v2')?.last, 'false');
    expect(find.byType(BackdropFilter), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('profile-liquid-glass-option')));
    await tester.pumpAndSettle();
    expect(container.read(appearanceProvider).liquidGlass, isTrue);
    expect(storage.getStringList('appearance.v2')?.last, 'true');
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Light, Dark and System switch actual theme brightness', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [appearanceStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _ThemeApp()),
    );
    for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.system]) {
      await tester.tap(find.byKey(ValueKey('mode-${mode.name}')));
      await tester.pumpAndSettle();
      expect(container.read(appearanceProvider).mode, mode);
      expect(
        Theme.of(tester.element(find.byType(AppearanceScreen))).brightness,
        mode == ThemeMode.light ? Brightness.light : Brightness.dark,
      );
    }
    final before = container.read(appearanceProvider);
    expect(before.surprise(Random(1)).mode, ThemeMode.system);
  });

  test('failed storage leaves the current theme unchanged', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final before = container.read(appearanceProvider);
    await expectLater(
      container
          .read(appearanceProvider.notifier)
          .apply(before.copyWith(seed: Colors.green)),
      throwsStateError,
    );
    expect(container.read(appearanceProvider), same(before));
  });

  testWidgets('Surprise me changes the theme and Undo restores it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [appearanceStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _ThemeApp()),
    );
    final before = container.read(appearanceProvider).seed;
    await tester.ensureVisible(find.byKey(const Key('surprise-theme')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('surprise-theme')));
    await tester.pumpAndSettle();
    expect(container.read(appearanceProvider).seed, isNot(before));
    expect(
      ThemePalette.nameFor(container.read(appearanceProvider).seed),
      'Your discovery',
    );
    expect(find.widgetWithText(TextButton, 'Undo'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Undo'))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(container.read(appearanceProvider).seed, before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screens and enlarged text keep controls reachable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final storage = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appearanceStorageProvider.overrideWithValue(storage)],
        child: const _ThemeApp(scale: 2),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Restore original look'), 450);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test(
    'Liquid Glass themes translucent shared surfaces without affecting Classic',
    () {
      int alpha(Color color) => color.toARGB32() >> 24;
      for (final brightness in Brightness.values) {
        final liquid = AppTheme.fromAppearance(
          const Appearance(glass: GlassStyle.crystal),
          useGoogleFonts: false,
          brightness: brightness,
        );
        expect(alpha(liquid.colorScheme.surface), lessThan(255));
        expect(alpha(liquid.cardTheme.color!), lessThan(255));
        expect(alpha(liquid.dialogTheme.backgroundColor!), lessThan(255));
        expect(alpha(liquid.bottomSheetTheme.backgroundColor!), lessThan(255));
        expect(alpha(liquid.inputDecorationTheme.fillColor!), lessThan(255));

        final classic = AppTheme.fromAppearance(
          const Appearance(liquidGlass: false),
          useGoogleFonts: false,
          brightness: brightness,
        );
        expect(alpha(classic.colorScheme.surface), 255);
        expect(alpha(classic.cardTheme.color!), 255);
        expect(alpha(classic.inputDecorationTheme.fillColor!), 255);

        final accessible = AppTheme.fromAppearance(
          const Appearance(),
          useGoogleFonts: false,
          brightness: brightness,
          highContrast: true,
        );
        expect(alpha(accessible.colorScheme.surface), 255);
        expect(alpha(accessible.cardTheme.color!), 255);
      }
    },
  );

  testWidgets('solid and high contrast remove glass blur', (tester) async {
    for (final style in GlassStyle.values) {
      for (final highContrast in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.fromAppearance(
              Appearance(glass: style),
              useGoogleFonts: false,
            ),
            home: MediaQuery(
              data: MediaQueryData(highContrast: highContrast),
              child: const Scaffold(
                body: LiquidGlassContainer(child: Text('Glass')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(BackdropFilter),
          highContrast || style == GlassStyle.solid
              ? findsNothing
              : findsOneWidget,
        );
      }
    }
  });
}
