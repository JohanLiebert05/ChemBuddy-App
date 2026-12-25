import 'dart:io';
import 'dart:convert';

import 'package:chem_buddy/data/local/local_store.dart';
import 'package:chem_buddy/data/models/exam_intelligence_models.dart';
import 'package:chem_buddy/data/services/exam_intelligence_engine.dart';
import 'package:chem_buddy/data/services/exam_intelligence_repository.dart';
import 'package:chem_buddy/data/services/exam_pdf_generator.dart';
import 'package:chem_buddy/data/services/pdf_document_inspector.dart';
import 'package:chem_buddy/presentation/screens/exam_intelligence_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

Uint8List _makePyqPdf(int year, List<String> lines) {
  final doc = sf.PdfDocument();
  final page = doc.pages.add();
  final font = sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 11);
  var y = 20.0;
  page.graphics.drawString(
    'MSc Organic Chemistry Examination $year',
    font,
    bounds: Rect.fromLTWH(20, y, 500, 18),
  );
  y += 24;
  for (final line in lines) {
    page.graphics.drawString(line, font, bounds: Rect.fromLTWH(20, y, 500, 32));
    y += 36;
  }
  final bytes = Uint8List.fromList(doc.saveSync());
  doc.dispose();
  return bytes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chembuddy_ei_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall call) async => tempDir.path,
        );
    Hive.init(tempDir.path);
    await HiveBoxes.openAll();
  });

  setUp(() async {
    await LocalStore().clearAll();
  });

  tearDownAll(() async {
    try {
      await Hive.close().timeout(const Duration(seconds: 2));
    } catch (_) {}
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  group('ChemBuddy Exam Intelligence — Full E2E Pipeline & 2/Day Quota', () {
    test('processes 5 multi-year PYQ PDFs, detects repetition & trends, predicts probable questions, enforces 2 papers/day quota, exports valid PDFs & evaluates attempt', () async {
      final repo = ExamIntelligenceRepository(store: LocalStore());
      final engine = ExamIntelligenceEngine(repository: repo);
      final today = DateTime(2026, 12, 19, 9, 30);

      final project = await repo.createProject(
        examName: 'Organic Chemistry Sem 1',
        subject: 'Organic Chemistry',
        university: 'State University',
        totalMarks: 70,
        durationMinutes: 180,
        syllabusText: 'Pericyclic Reactions\nAromaticity\nPhotochemistry of Ketones\nStereochemistry',
      );

      final years = [2020, 2021, 2022, 2023, 2024];
      final docs = <ExamDocument>[];
      final allQs = <ExtractedExamQuestion>[];

      for (final yr in years) {
        final bytes = _makePyqPdf(yr, [
          'SECTION A',
          'Q1. State Huckel 4n+2 rule of aromaticity with benzene example. [2 marks]',
          'SECTION B',
          'Q2. Explain the Diels-Alder [4+2] cycloaddition reaction mechanism and endo selectivity. [5 marks]',
          'SECTION C',
          'Q3. Compare SN1 and SN2 nucleophilic substitution mechanisms with stereochemical Walden inversion. [10 marks]',
        ]);
        final rawDoc = ExamDocument(
          id: 'doc-$yr',
          projectId: project.id,
          filename: 'Organic_PYQ_$yr.pdf',
          localPath: 'memory://doc-$yr',
          category: ExamDocCategory.previousYearPaper,
          fileSizeBytes: bytes.length,
          uploadedAt: today,
        );
        final stagesSeen = <DocProcessingStage>[];
        final res = await engine.processDocument(
          document: rawDoc,
          bytes: bytes,
          onStage: stagesSeen.add,
        );
        expect(res.document.stage, DocProcessingStage.completed);
        expect(res.document.inferredYear, yr);
        expect(res.questions.length, 3);
        expect(stagesSeen, contains(DocProcessingStage.extracting));
        expect(stagesSeen, contains(DocProcessingStage.completed));
        docs.add(res.document);
        allQs.addAll(res.questions);
      }

      // Historical analysis
      final analysis = engine.analyzeHistory(
        documents: docs,
        questions: allQs,
        syllabusText: project.syllabusText,
      );
      expect(analysis.totalPapers, 5);
      expect(analysis.yearsCovered, [2020, 2021, 2022, 2023, 2024]);
      expect(analysis.totalQuestions, 15);
      expect(analysis.repeatedClusters.isNotEmpty, isTrue);
      expect(
        analysis.uncoveredSyllabusTopics.any(
          (t) => t.toLowerCase().contains('photochemistry'),
        ),
        isTrue,
      );

      // Probable questions
      final probable = engine.predictProbableQuestions(
        analysis: analysis,
        questions: allQs,
      );
      expect(probable.isNotEmpty, isTrue);
      expect(
        probable.any((p) => p.priority == HistoricalPriority.veryHigh),
        isTrue,
      );

      final readyProject = project.copyWith(
        documents: docs,
        extractedQuestions: allQs,
        analysis: analysis,
        probableQuestions: probable,
      );
      await repo.saveProject(readyProject);

      // Generate 2 distinct predicted papers (maximum allowed per day in testing phase)
      expect(repo.remainingPapersToday(today), 2);
      final papers = await engine.generatePapers(
        project: readyProject,
        strategies: const [
          PaperStrategy.highPriorityPredicted,
          PaperStrategy.historicalPattern,
        ],
        nowOverride: today,
      );
      expect(papers.length, 2);
      expect(papers[0].computedTotalMarks, lessThan(70));
      expect(papers[1].computedTotalMarks, lessThan(70));
      expect(papers[0].totalMarks, papers[0].computedTotalMarks);
      expect(papers[0].questions, hasLength(3));
      final restoredPaper = GeneratedExamPaper.fromJson(papers[0].toJson());
      expect(restoredPaper.questions.first.sourceRefs, isNotEmpty);
      expect(restoredPaper.questions.first.answerSourceRefs, isEmpty);
      for (final question in papers[0].questions) {
        expect(allQs.any((source) => source.text == question.question), isTrue);
        expect(question.sourceRefs, isNotEmpty);
        expect(question.suggestedAnswer, isEmpty);
        expect(question.markingScheme, isEmpty);
        expect(question.answerSourceRefs, isEmpty);
      }
      expect(repo.remainingPapersToday(today), 0);

      // Attempting a 3rd paper on the same day MUST be blocked with testing-phase notice!
      await expectLater(
        () => engine.generatePapers(
          project: readyProject,
          strategies: const [PaperStrategy.conceptualUnderstanding],
          nowOverride: today,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('We are still in the testing phase'),
          ),
        ),
      );

      // Real PDF generation & round-trip verification via PdfDocumentInspector
      final paperPdf = ExamPdfGenerator.generateQuestionPaperPdf(papers[0]);
      final keyPdf = ExamPdfGenerator.generateAnswerKeyPdf(papers[0]);
      final combinedPdf = ExamPdfGenerator.generateCombinedPapersPdf(papers);

      final parsedPaper = PdfDocumentInspector.inspect(paperPdf);
      expect(parsedPaper.errorMessage, isNull);
      expect(parsedPaper.metadata.pageCount, greaterThanOrEqualTo(1));
      expect(parsedPaper.search('SECTION A').isNotEmpty, isTrue);
      expect(parsedPaper.search('Organic_PYQ_2020.pdf').isNotEmpty, isTrue);

      final parsedKey = PdfDocumentInspector.inspect(keyPdf);
      expect(parsedKey.errorMessage, isNull);
      expect(parsedKey.search('ANSWER-KEY AVAILABILITY').isNotEmpty, isTrue);
      expect(
        parsedKey.search('No source-verified answer excerpt').isNotEmpty,
        isTrue,
      );

      final parsedCombined = PdfDocumentInspector.inspect(combinedPdf);
      expect(parsedCombined.metadata.pageCount, greaterThanOrEqualTo(2));

      // Interactive exam attempt evaluation
      final attempt = engine.evaluateAttempt(
        project: readyProject,
        paper: papers[0],
        answers: {
          papers[0].questions.first.number: 'Huckel 4n+2 rule defines aromaticity with 6 pi electrons in planar cyclic conjugated benzene.',
        },
        startedAt: today,
        durationSeconds: 1800,
      );
      expect(attempt.maxMarks, 0);
      expect(attempt.totalEstimatedMarks, 0);
      expect(attempt.unscoredQuestions, hasLength(papers[0].questions.length));
      expect(
        ExamAttemptRecord.fromJson(attempt.toJson()).unscoredQuestions,
        attempt.unscoredQuestions,
      );
    });

    test(
      'unheaded text and missing marks are not promoted to scored questions',
      () async {
        final repo = ExamIntelligenceRepository(store: LocalStore());
        final engine = ExamIntelligenceEngine(repository: repo);
        final project = await repo.createProject(
          examName: 'Parser evidence checks',
          subject: 'Chemistry',
        );
        final textDoc = ExamDocument(
          id: 'plain-text',
          projectId: project.id,
          filename: 'notes.txt',
          localPath: 'memory://notes',
          category: ExamDocCategory.previousYearPaper,
          fileSizeBytes: 80,
          uploadedAt: DateTime(2026),
        );

        final proseResult = await engine.processDocument(
          document: textDoc,
          bytes: Uint8List.fromList(
            utf8.encode(
              'Aromaticity depends on conjugation and electron delocalization. '
              'This is explanatory prose rather than a numbered exam question.',
            ),
          ),
        );
        expect(proseResult.questions, isEmpty);

        final unmarkedResult = await engine.processDocument(
          document: ExamDocument(
            id: 'unmarked-text',
            projectId: project.id,
            filename: 'unmarked.txt',
            localPath: 'memory://unmarked',
            category: ExamDocCategory.previousYearPaper,
            fileSizeBytes: 80,
            uploadedAt: DateTime(2026),
          ),
          bytes: Uint8List.fromList(
            utf8.encode(
              'SECTION A\nQ1. State the Hückel rule for aromaticity in conjugated cyclic systems.',
            ),
          ),
        );
        expect(unmarkedResult.questions, hasLength(1));
        expect(unmarkedResult.questions.single.marks, 0);
        expect(unmarkedResult.questions.single.needsReview, isTrue);
      },
    );

    testWidgets(
      'ExamIntelligenceScreen displays testing-phase 2-paper daily notice and empty state',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ExamIntelligenceScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Exam Intelligence'), findsOneWidget);
        expect(
          find.text(ExamIntelligenceRepository.testingPhaseNotice),
          findsOneWidget,
        );
        expect(find.text('2 / 2 left today'), findsOneWidget);
        expect(find.text('Create Your First Exam Project'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });
}
