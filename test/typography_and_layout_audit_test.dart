import 'dart:io';

import 'package:chem_buddy/core/theme/app_theme.dart';
import 'package:chem_buddy/core/theme/app_typography.dart';
import 'package:chem_buddy/core/theme/appearance.dart';
import 'package:chem_buddy/core/widgets/glow_card.dart';
import 'package:chem_buddy/data/local/local_store.dart';
import 'package:chem_buddy/presentation/screens/beta_feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chembuddy_typo_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall call) async => tempDir.path,
        );
    Hive.init(tempDir.path);
    await HiveBoxes.openAll();
  });

  group('Typography & Spacing System Contract', () {
    test('AppSpacing tokens are strict multiples of 4dp', () {
      for (final value in [
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.base,
        AppSpacing.section,
        AppSpacing.major,
        AppSpacing.lg,
      ]) {
        expect(value % 4, 0, reason: 'Spacing $value should be a multiple of 4');
      }
    });

    test('AppTheme builds consistent TextTheme scale in dark and light modes', () {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = AppTheme.fromAppearance(
          const Appearance(),
          useGoogleFonts: false,
          brightness: brightness,
        );
        final tt = theme.textTheme;
        expect(tt.headlineMedium?.fontSize, 26);
        expect(tt.headlineMedium?.fontWeight, FontWeight.w700);
        expect(tt.titleLarge?.fontSize, 19.5);
        expect(tt.titleLarge?.fontWeight, FontWeight.w600);
        expect(tt.titleMedium?.fontSize, 16);
        expect(tt.titleMedium?.fontWeight, FontWeight.w600);
        expect(tt.bodyMedium?.fontSize, 14);
        expect(tt.bodySmall?.fontSize, 12.5);
        expect(tt.labelLarge?.fontSize, 14.5);
        expect(tt.labelSmall?.fontSize, 11.5);
      }
    });
  });

  group('Responsive Small-Screen & Large-Text Overflow Safety', () {
    testWidgets(
      'Shared GlowCard, SectionTitle, and PrimaryButton render without overflow at 320px width and 1.35x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.fromAppearance(
              const Appearance(),
              useGoogleFonts: false,
              brightness: Brightness.dark,
            ),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.35),
              ),
              child: Scaffold(
                body: ListView(
                  padding: AppSpacing.screen,
                  children: [
                    SectionTitle(
                      'Organic Reaction Mechanisms & Pericyclic Rules',
                      icon: Icons.science_outlined,
                      action: TextButton(
                        onPressed: () {},
                        child: const Text('See all'),
                      ),
                    ),
                    GlowCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nucleophilic Substitution (SN1 vs SN2)'),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: 'Start Interactive Mechanism Review',
                            icon: Icons.play_arrow_rounded,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'BetaFeedbackScreen renders cleanly in both dark and light themes on 360px phone',
      (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (final brightness in [Brightness.dark, Brightness.light]) {
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.fromAppearance(
                  const Appearance(),
                  useGoogleFonts: false,
                  brightness: brightness,
                ),
                home: const BetaFeedbackScreen(),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 150));
          expect(tester.takeException(), isNull);
          expect(find.text('Beta Feedback & Version'), findsOneWidget);
        }
      },
    );
  });
}
