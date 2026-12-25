import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

import 'package:chem_buddy/core/constants/app_identity.dart';
import 'package:chem_buddy/core/theme/appearance.dart';
import 'package:chem_buddy/core/theme/app_theme.dart';
import 'package:chem_buddy/core/widgets/feature_visual.dart';
import 'package:chem_buddy/data/models/beta_analytics_models.dart';
import 'package:chem_buddy/data/models/inorganic_study.dart';
import 'package:chem_buddy/data/remote/notification_service.dart';
import 'package:chem_buddy/data/services/expanded_organic_reactions.dart';
import 'package:chem_buddy/data/services/expanded_reaction_3d_models.dart';
import 'package:chem_buddy/data/services/gemini_orchestrator.dart';
import 'package:chem_buddy/data/services/inorganic_curriculum.dart';
import 'package:chem_buddy/data/services/reaction_3d_database.dart';
import 'package:chem_buddy/data/services/reaction_mechanism_service.dart';
import 'package:chem_buddy/data/services/spectroscopy_isomer_engine.dart';
import 'package:chem_buddy/presentation/screens/app_license_screen.dart';
import 'package:chem_buddy/presentation/widgets/inorganic_study_diagram.dart';
import 'package:chem_buddy/presentation/widgets/mechanism_step_viewer.dart';
import 'package:chem_buddy/presentation/widgets/spectroscopy_solver_workspace.dart';

void main() {
  group('Master Chemistry Upgrade — Organic Reaction Library & 2D SVGs', () {
    test('deduplicated reaction library has 70+ unique verified reactions across all 7 categories', () {
      final all = ReactionMechanismService.curatedMechanisms;
      final ids = all.map((m) => m.id).toSet();

      expect(all.length, greaterThanOrEqualTo(70));
      expect(ids.length, all.length, reason: 'Duplicate reaction IDs must be deduplicated');

      // Spot-check all 7 requested categories (A–G)
      for (final requiredId in [
        'sn1',
        'sn2',
        'allylic_bromination_nbs',
        'snar_addition_elimination',
        'e1cb_elimination',
        'hofmann_elimination',
        'markovnikov_hydrohalogenation',
        'anti_markovnikov_radical_hbr',
        'hydroboration_oxidation',
        'pcc_alcohol_oxidation',
        'alkene_ozonolysis',
        'clemmensen_reduction',
        'wolff_kishner_reduction',
        'rosenmund_reduction',
        'crossed_aldol',
        'dieckmann_condensation',
        'perkin_reaction',
        'haloform_reaction',
        'aromatic_nitration',
        'friedel_crafts_alkylation',
        'friedel_crafts_acylation',
        'hofmann_rearrangement',
        'wolff_rearrangement',
        'fries_rearrangement',
        'benzilic_acid_rearrangement',
        'reimer_tiemann',
        'kolbe_schmitt',
        'sandmeyer_reaction',
        'gattermann_reaction',
        'balz_schiemann',
        'gabriel_phthalimide',
        'carbylamine_reaction',
        'hvz_reaction',
      ]) {
        expect(
          all.any((m) => m.id == requiredId),
          isTrue,
          reason: 'Expected reaction "$requiredId" to be present',
        );
      }
    });

    test('every expanded organic reaction produces valid XML SVGs with electron-arrows group', () {
      expect(ExpandedOrganicReactions.all.length, greaterThanOrEqualTo(35));
      for (final mech in ExpandedOrganicReactions.all) {
        expect(mech.steps.length, greaterThanOrEqualTo(2), reason: mech.id);
        for (final step in mech.steps) {
          expect(step.svgContent, isNotNull, reason: '${mech.id} step ${step.stepNumber}');
          final doc = XmlDocument.parse(step.svgContent!);
          final arrowGroups = doc.descendants
              .whereType<XmlElement>()
              .where((e) => e.getAttribute('id') == 'electron-arrows')
              .toList();
          expect(
            arrowGroups,
            isNotEmpty,
            reason: '${mech.id} step ${step.stepNumber} must contain id="electron-arrows"',
          );
          final paths = arrowGroups.first.findAllElements('path').toList();
          expect(paths, isNotEmpty, reason: '${mech.id} step ${step.stepNumber} must draw curved arrows');
        }
      }
    });
  });

  group('Master Chemistry Upgrade — 3D Molecular Products & Inorganic Models', () {
    test('new organic reaction products resolve valid 3D coordinates and bonds', () {
      for (final id in [
        'aromatic_nitration',
        'markovnikov_hydrohalogenation',
        'hydroboration_oxidation',
        'friedel_crafts_acylation',
        'haloform_reaction',
        'reimer_tiemann',
      ]) {
        expect(Reaction3DDatabase.has3D(id), isTrue, reason: 'Expected 3D set for $id');
        final set3d = Reaction3DDatabase.get3DSet(id)!;
        expect(set3d.reactant.atoms, isNotEmpty);
        expect(set3d.product.atoms, isNotEmpty);
        expect(set3d.product.bonds, isNotEmpty);
      }
    });

    test('inorganic 3D models resolve cleanly for VSEPR, coordination, organometallic & solid state', () {
      for (final kind in ['vsepr', 'cft', 'coordination', 'organometallic', 'solid_state']) {
        final model = ExpandedReaction3DModels.inorganicModelForDiagram(kind);
        expect(model, isNotNull, reason: 'Expected 3D model for diagram "$kind"');
        expect(model!.atoms.length, greaterThanOrEqualTo(5));
        expect(model.bonds, isNotEmpty);
      }
    });
  });

  group('Master Chemistry Upgrade — Inorganic Chemistry Expansion', () {
    test('inorganic curriculum expanded to 80 lessons across 16 chapters with valid progress decoding', () {
      expect(inorganicChapters.length, 16);
      expect(inorganicLessons.length, 80);
      expect(kInorganicLessonCount, 80);

      // Verify sequential numbering 1..80 and 3 mastery questions per lesson
      for (var i = 0; i < inorganicLessons.length; i++) {
        final lesson = inorganicLessons[i];
        expect(lesson.number, i + 1);
        expect(lesson.questions.length, 3);
      }

      // Verify InorganicProgress decodes level 80 cleanly
      final progress = InorganicProgress(scores: {80: 3}, session: InorganicSession(lesson: 80, minutes: 10));
      final decoded = InorganicProgress.decode(progress.toJson());
      expect(decoded.scores[80], 3);
      expect(decoded.session?.lesson, 80);
    });
  });

  group('Master Chemistry Upgrade — Widget Rendering (Dark & Light Themes)', () {
    testWidgets('MechanismStepViewer renders large SVG, speed toggle, reset & fullscreen controls', (tester) async {
      final mech = ReactionMechanismService.curatedMechanisms
          .firstWhere((m) => m.id == 'aromatic_nitration');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: MechanismStepViewer(mechanism: mech),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.textContaining('2e⁻ Pair', findRichText: true), findsOneWidget);
      expect(find.text('1.0x'), findsOneWidget);
      expect(find.byTooltip('Expand fullscreen diagram'), findsOneWidget);
      expect(find.byTooltip('Reset to step 1'), findsOneWidget);

      // Scroll speed chip into view and tap to cycle 1.0x -> 1.5x
      await tester.ensureVisible(find.text('1.0x'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1.0x'));
      await tester.pump();
      expect(find.text('1.5x'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('All 13 InorganicStudyDiagram kinds render without error in Dark & Light themes', (tester) async {
      const kinds = [
        'orbital',
        'vsepr',
        'cft',
        'redox',
        'coordination',
        'organometallic',
        'cluster_bio',
        'mo_diagram',
        'solid_state',
        'ellingham',
        'main_group',
        'qualitative_analysis',
        'catalytic_cycle',
      ];

      for (final theme in [
        AppTheme.dark,
        AppTheme.fromAppearance(const Appearance(mode: ThemeMode.light)),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: ListView(
                children: [
                  for (final k in kinds)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: InorganicStudyDiagram(kind: k),
                    ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Spectroscopy Hub — Isomer Results & Zero-Hallucination Engine', () {
    test('discriminates C8H10 xylene isomers by 13C symmetry and rules out ethylbenzene', () {
      final report = SpectroscopyIsomerEngine.analyze(
        rawFormula: 'C8H10',
        protonPeaks: const [2.31, 7.06],
        carbonPeaks: const [21.0, 129.0, 134.7],
        msPeaks: const [106, 91],
      );
      expect(report.isValidFormula, isTrue);
      expect(report.hasHardContradiction, isFalse);
      expect(report.rankedIsomers.length, 4);
      expect(report.rankedIsomers.first.entry.name, 'p-Xylene');
      expect(report.rankedIsomers.first.status, IsomerMatchStatus.bestMatch);

      final ethylbenzene = report.rankedIsomers
          .firstWhere((r) => r.entry.name == 'Ethylbenzene');
      expect(ethylbenzene.status, IsomerMatchStatus.ruledOut);
    });

    test('discriminates C8H8O functional isomers (Acetophenone vs Aldehydes vs Epoxide)', () {
      final report = SpectroscopyIsomerEngine.analyze(
        rawFormula: 'C8H8O',
        irPeaks: const [1685, 1600, 1450, 3050],
        protonPeaks: const [2.60, 7.50, 7.95],
        carbonPeaks: const [26.6, 128.3, 128.6, 133.1, 137.1, 198.1],
        msPeaks: const [120, 105, 77],
      );
      expect(report.rankedIsomers.first.entry.name, 'Acetophenone');
      expect(report.rankedIsomers.first.status, IsomerMatchStatus.bestMatch);
      expect(
        report.rankedIsomers
            .where((r) => r.entry.name != 'Acetophenone')
            .every((r) => r.status == IsomerMatchStatus.ruledOut),
        isTrue,
      );
    });

    test('flags impossible spectral contradictions instead of hallucinating structures', () {
      final report = SpectroscopyIsomerEngine.analyze(
        rawFormula: 'C4H10O', // DBE = 0 (saturated!)
        irPeaks: const [1715], // impossible C=O
        protonPeaks: const [7.30], // impossible aromatic H
      );
      expect(report.hasHardContradiction, isTrue);
      expect(report.contradictions.length, greaterThanOrEqualTo(2));
      expect(
        report.rankedIsomers.any((r) => r.status == IsomerMatchStatus.bestMatch),
        isFalse,
      );
    });

    test('never invents fake isomers for uncatalogued formulas', () {
      final report = SpectroscopyIsomerEngine.analyze(rawFormula: 'C9H10O2');
      expect(report.isValidFormula, isTrue);
      expect(report.dbe, 5.0);
      expect(report.rankedIsomers, isEmpty);
      expect(report.allowedFunctionalFamilies, isNotEmpty);
    });

    testWidgets('SpectroscopySolverWorkspace renders Isomer Explorer card cleanly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: SpectroscopySolverWorkspace()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('isomer-results-card')), findsOneWidget);
      expect(find.textContaining('Isomer Explorer'), findsOneWidget);
      expect(find.text('Acetophenone'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('Ask AI Fast Mode & Notification Schedule Timings', () {
    test('GeminiOrchestrator applies tighter token budgets for fast modes', () {
      expect(GeminiOrchestrator.isFastMode('quick'), isTrue);
      expect(GeminiOrchestrator.isFastMode('simple'), isTrue);
      expect(GeminiOrchestrator.isFastMode('2m'), isTrue);
      expect(GeminiOrchestrator.isFastMode('10m'), isFalse);
      expect(GeminiOrchestrator.maxTokensForMode('quick'), lessThanOrEqualTo(1000));
      expect(
        GeminiOrchestrator.maxTokensForMode('10m'),
        greaterThan(GeminiOrchestrator.maxTokensForMode('quick')),
      );
    });

    test('NotificationService defines non-overlapping scheduled daily timings and banter', () {
      expect(NotificationService.dailyBriefingHour, 8);
      expect(NotificationService.missingSubjectsBanterHour, 10);
      expect(NotificationService.eveningStudyBanterHour, 20);
      expect(NotificationService.scheduledTimingsOverview.length, greaterThanOrEqualTo(5));
      expect(NotificationService.wittyStudyBanter.length, greaterThanOrEqualTo(10));
      final sem1Banter = NotificationService.buildMissingSubjectsBanter(1);
      expect(sem1Banter.title, contains('1st Sem'));
    });
  });

  group('v3.9.13 Editorial Feature Visuals & Version Consistency', () {
    test('AppVersionConfig matches v3.9.13 build 47 and all 14 bespoke feature assets exist', () {
      expect(AppIdentity.version, '3.9.13');
      expect(AppIdentity.buildNumber, 47);
      expect(AppVersionConfig.versionName, '3.9.13');
      expect(AppVersionConfig.buildNumber, 47);

      const assets = [
        FeatureVisualAssets.organic,
        FeatureVisualAssets.inorganic,
        FeatureVisualAssets.curious,
        FeatureVisualAssets.intuitionLab,
        FeatureVisualAssets.examIntel,
        FeatureVisualAssets.spectroscopy,
        FeatureVisualAssets.toolkit,
        FeatureVisualAssets.pericyclic,
        FeatureVisualAssets.mechanisms,
        FeatureVisualAssets.flashcards,
        FeatureVisualAssets.pdfLibrary,
        FeatureVisualAssets.periodicTable,
        FeatureVisualAssets.chemdraw,
        FeatureVisualAssets.classes,
        FeatureVisualAssets.newsletter,
        FeatureVisualAssets.compounds,
      ];
      for (final path in assets) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Missing feature asset: $path');
        expect(file.lengthSync(), greaterThan(20 * 1024), reason: 'Asset too small: $path');
      }
    });

    testWidgets('FeatureThumb and FeatureBannerStrip render cleanly in Dark and Light themes', (tester) async {
      for (final theme in [
        AppTheme.dark,
        AppTheme.fromAppearance(const Appearance(mode: ThemeMode.light)),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Column(
                children: [
                  FeatureThumb(
                    asset: FeatureVisualAssets.organic,
                    fallbackIcon: Icons.science_outlined,
                  ),
                  SizedBox(height: 12),
                  FeatureBannerStrip(
                    asset: FeatureVisualAssets.spectroscopy,
                    fallbackIcon: Icons.graphic_eq_rounded,
                    badgeLabel: 'Spectroscopy',
                    trailingCaption: 'NMR · FT-IR',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Root LICENSE exists and AppLicenseScreen renders MIT License cleanly', (tester) async {
      final licenseFile = File('LICENSE');
      expect(licenseFile.existsSync(), isTrue);
      expect(licenseFile.readAsStringSync(), contains('MIT License'));
      expect(licenseFile.readAsStringSync(), contains('Prajwal A Kambar'));

      registerChemBuddyLicense();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const AppLicenseScreen(),
        ),
      );
      await tester.pump();
      expect(find.textContaining('MIT Software License'), findsOneWidget);
      expect(find.textContaining('Prajwal A Kambar'), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('open-oss-licenses-btn')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('open-oss-licenses-btn')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
