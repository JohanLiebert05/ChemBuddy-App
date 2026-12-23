import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../core/utils/chemistry_text_formatter.dart';
import '../models/exam_intelligence_models.dart';
import 'exam_intelligence_repository.dart';
import 'pdf_document_inspector.dart';

/// Core Exam Intelligence pipeline:
/// 1) Multi-stage PDF/text extraction with page-level traceability
/// 2) Deterministic historical frequency, repetition & marks analysis
/// 3) Evidence-based probable question prediction
/// 4) Source-only practice papers with page-level question citations
///    (and the 2-papers-per-day testing-phase quota)
class ExamIntelligenceEngine {
  ExamIntelligenceEngine({ExamIntelligenceRepository? repository})
    : _repo = repository ?? ExamIntelligenceRepository();

  final ExamIntelligenceRepository _repo;
  final _uuid = const Uuid();

  static const _chemistryTaxonomy = <String, (String chapter, List<String> kw)>{
    'Pericyclic & FMO Theory': (
      'Pericyclic Reactions',
      [
        'pericyclic',
        'diels-alder',
        'diels alder',
        'woodward',
        'hoffmann',
        'electrocyclic',
        'sigmatropic',
        'cycloaddition',
        'cope',
        'claisen',
        'conrotatory',
        'disrotatory',
        'homo',
        'lumo',
        'fmo',
      ],
    ),
    'Aromaticity & Hückel Rule': (
      'Aromaticity & Bonding',
      [
        'aromatic',
        'huckel',
        'hückel',
        '4n+2',
        'antiaromatic',
        'benzene',
        'annulene',
        'frost circle',
        'resonance',
      ],
    ),
    'Nucleophilic Substitution (SN1/SN2)': (
      'Reaction Mechanisms',
      [
        'sn1',
        'sn2',
        'nucleophilic substitution',
        'walden',
        'carbocation',
        'neighbouring group',
        'ngp',
        'anchimeric',
      ],
    ),
    'Elimination Reactions (E1/E2/E1cb)': (
      'Reaction Mechanisms',
      [
        'elimination',
        'e1cb',
        'zaitsev',
        'hofmann',
        'saytzeff',
        'anti-periplanar',
      ],
    ),
    'Carbonyl & Enolate Chemistry': (
      'Carbonyl & Named Reactions',
      [
        'aldol',
        'claisen',
        'cannizzaro',
        'wittig',
        'grignard',
        'michael',
        'robinson',
        'enolate',
        'benzoin',
        'perkin',
        'knoevenagel',
        'mannich',
      ],
    ),
    'Molecular Rearrangements': (
      'Named Rearrangements',
      [
        'beckmann',
        'pinacol',
        'wagner-meerwein',
        'curtius',
        'hofmann rearrangement',
        'baeyer-villiger',
        'favorskii',
        'fries',
        'rearrangement',
      ],
    ),
    'Stereochemistry & Conformational Analysis': (
      'Stereochemistry',
      [
        'stereochemistry',
        'chirality',
        'enantiomer',
        'diastereomer',
        'conformational',
        'cyclohexane',
        'atropisomer',
        'cahn-ingold',
        'optical activity',
        'prochiral',
      ],
    ),
    'Spectroscopy (IR, NMR, UV, MS)': (
      'Spectroscopy',
      [
        'nmr',
        'infrared',
        'ir spectrum',
        'mass spectrometry',
        'mclafferty',
        'uv-vis',
        'woodward-fieser',
        'chemical shift',
        'coupling constant',
        'dept',
        'cosy',
        'fermi doublet',
      ],
    ),
    'Coordination Chemistry & CFT/LFT': (
      'Coordination Chemistry',
      [
        'crystal field',
        'cfse',
        'jahn-teller',
        'spectrochemical',
        'orgel',
        'tanabe-sugano',
        'nephelauxetic',
        'trans effect',
        'chelate',
        'ligand field',
        'octahedral',
        'tetrahedral',
      ],
    ),
    'Organometallics & Catalysis': (
      'Organometallic Chemistry',
      [
        '18-electron',
        '18 electron',
        'metal carbonyl',
        'wilkinson',
        'ziegler-natta',
        'ferrocene',
        'metallocene',
        'oxidative addition',
        'reductive elimination',
        'wade',
        'borane',
        'cluster',
      ],
    ),
    'Quantum Chemistry & Group Theory': (
      'Quantum & Symmetry',
      [
        'schrodinger',
        'schrödinger',
        'particle in a box',
        'harmonic oscillator',
        'perturbation',
        'variation theorem',
        'point group',
        'character table',
        'irreducible',
        'symmetry',
        'hamiltonian',
      ],
    ),
    'Thermodynamics & Chemical Kinetics': (
      'Physical Chemistry',
      [
        'thermodynamic',
        'entropy',
        'gibbs',
        'arrhenius',
        'eyring',
        'activation energy',
        'steady state',
        'rate law',
        'michaelis-menten',
        'partition function',
        'fugacity',
        'chemical potential',
      ],
    ),
    'Electrochemistry & Surface Chemistry': (
      'Electrochemistry & Surfaces',
      [
        'nernst',
        'debye-huckel',
        'butler-volmer',
        'overpotential',
        'langmuir',
        'freundlich',
        'bet isotherm',
        'adsorption',
        'conductance',
        'kohlrausch',
      ],
    ),
    'Analytical & Separation Methods': (
      'Analytical Chemistry',
      [
        'hplc',
        'chromatography',
        'van deemter',
        'voltammetry',
        'polarography',
        'aas',
        'icp',
        'titration',
        'potentiometry',
        'tga',
        'dsc',
      ],
    ),
    'Green & Medicinal Chemistry': (
      'Applied & Green Chemistry',
      [
        'green chemistry',
        'atom economy',
        'ionic liquid',
        'supercritical',
        'nanoparticle',
        'polymer',
        'sar',
        'pharmacophore',
      ],
    ),
  };

  /// Multi-stage processing of an uploaded PDF or plain-text document.
  Future<({ExamDocument document, List<ExtractedExamQuestion> questions})>
  processDocument({
    required ExamDocument document,
    required Uint8List bytes,
    void Function(DocProcessingStage stage)? onStage,
  }) async {
    void emit(DocProcessingStage s) => onStage?.call(s);

    try {
      emit(DocProcessingStage.extracting);
      Map<int, String> pageTexts = {};
      var pageCount = 1;

      final lowerName = document.filename.toLowerCase();
      if (lowerName.endsWith('.pdf')) {
        final inspection = PdfDocumentInspector.inspect(
          bytes,
          maxIndexedPages: 120,
        );
        if (inspection.errorMessage != null &&
            inspection.metadata.pageCount == 0) {
          return (
            document: document.copyWith(
              stage: DocProcessingStage.failed,
              errorMessage: inspection.errorMessage,
            ),
            questions: const <ExtractedExamQuestion>[],
          );
        }
        pageCount = inspection.metadata.pageCount;
        pageTexts = inspection.pageTexts;
      } else {
        // Plain text / markdown / extracted syllabus or question bank
        final decoded = utf8.decode(bytes, allowMalformed: true).trim();
        if (decoded.isEmpty) {
          return (
            document: document.copyWith(
              stage: DocProcessingStage.failed,
              errorMessage: 'Document contains no readable text.',
            ),
            questions: const <ExtractedExamQuestion>[],
          );
        }
        pageTexts = {1: decoded};
        pageCount = 1;
      }

      // Infer exam year from filename or page 1 text
      final inferredYear =
          _inferYear(document.filename) ?? _inferYear(pageTexts[1] ?? '');

      if (document.category != ExamDocCategory.previousYearPaper) {
        emit(DocProcessingStage.verifying);
        emit(DocProcessingStage.completed);
        return (
          document: document.copyWith(
            pageCount: pageCount,
            inferredYear: inferredYear,
            extractedPageTexts: pageTexts,
            stage: DocProcessingStage.completed,
            clearError: true,
          ),
          questions: const <ExtractedExamQuestion>[],
        );
      }

      // Stage 3-6: Recognize questions, marks, topics, and verify
      emit(DocProcessingStage.recognizingQuestions);
      final extracted = <ExtractedExamQuestion>[];
      var currentSection = 'Section A';

      final sortedPages = pageTexts.keys.toList()..sort();
      for (final pageNum in sortedPages) {
        final rawPage = pageTexts[pageNum] ?? '';
        if (rawPage.trim().length < 25) {
          // Flag scanned/image-only page honestly instead of inventing questions
          extracted.add(
            ExtractedExamQuestion(
              id: _uuid.v4(),
              projectId: document.projectId,
              docId: document.id,
              docFilename: document.filename,
              examYear: inferredYear,
              questionNumber: 'Page $pageNum',
              section: currentSection,
              text:
                  'Unreadable or image-only page detected on page $pageNum of ${document.filename}. Please review manually or upload a clearer text PDF.',
              marks: 0,
              type: ExamQuestionType.shortAnswer,
              chapter: 'Review Required',
              topic: 'Unreadable Page',
              pageNumber: pageNum,
              needsReview: true,
              reviewNote: 'Low extractable text (< 25 chars).',
            ),
          );
          continue;
        }

        final lines = rawPage
            .split(RegExp(r'\r?\n'))
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList();

        final buffer = StringBuffer();
        String? activeQNum;

        void flushQuestion() {
          final body = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
          buffer.clear();
          if (body.length < 18) return;

          emit(DocProcessingStage.extractingMarks);
          final marks = _extractMarks(body);
          final cleanBody = _stripTrailingMarksTag(body);

          emit(DocProcessingStage.identifyingTopics);
          final (chapter, topic, concepts) = _classifyChemistryTopic(cleanBody);
          final qType = _classifyQuestionType(cleanBody, marks);
          final equations = _extractEquations(cleanBody);

          extracted.add(
            ExtractedExamQuestion(
              id: _uuid.v4(),
              projectId: document.projectId,
              docId: document.id,
              docFilename: document.filename,
              examYear: inferredYear,
              questionNumber: activeQNum ?? 'Q${extracted.length + 1}',
              section: currentSection,
              text: ChemistryTextFormatter.format(cleanBody),
              marks: marks,
              type: qType,
              chapter: chapter,
              topic: topic,
              concepts: concepts,
              equations: equations,
              pageNumber: pageNum,
              needsReview: marks == 0,
              reviewNote: marks == 0
                  ? 'Marks could not be inferred clearly.'
                  : '',
            ),
          );
        }

        final sectionRe = RegExp(
          r'^(SECTION|PART)\s+([A-Z0-9IVX]+)',
          caseSensitive: false,
        );
        final qStartRe = RegExp(
          r'^(?:Q\.?\s*(\d+[a-z]?)|(\d{1,2})\s*[\.\)]\s+)',
          caseSensitive: false,
        );

        for (final line in lines) {
          final secMatch = sectionRe.firstMatch(line);
          if (secMatch != null && line.length < 70) {
            flushQuestion();
            activeQNum = null;
            currentSection =
                '${secMatch.group(1)!.toUpperCase()} ${secMatch.group(2)!.toUpperCase()}';
            continue;
          }

          final qMatch = qStartRe.firstMatch(line);
          if (qMatch != null) {
            flushQuestion();
            final numStr = qMatch.group(1) ?? qMatch.group(2) ?? '';
            activeQNum = 'Q$numStr';
            final remainder = line.substring(qMatch.end).trim();
            buffer.write(remainder);
          } else if (activeQNum != null) {
            if (buffer.isNotEmpty) buffer.write(' ');
            buffer.write(line);
          }
        }
        flushQuestion();
      }

      emit(DocProcessingStage.verifying);
      emit(DocProcessingStage.completed);

      return (
        document: document.copyWith(
          pageCount: pageCount,
          inferredYear: inferredYear,
          extractedPageTexts: pageTexts,
          stage: DocProcessingStage.completed,
          clearError: true,
        ),
        questions: extracted,
      );
    } catch (e) {
      emit(DocProcessingStage.failed);
      return (
        document: document.copyWith(
          stage: DocProcessingStage.failed,
          errorMessage: 'Processing failed: $e',
        ),
        questions: const <ExtractedExamQuestion>[],
      );
    }
  }

  /// Deterministic historical pattern, frequency, repetition, and marks analysis.
  HistoricalAnalysisReport analyzeHistory({
    required List<ExamDocument> documents,
    required List<ExtractedExamQuestion> questions,
    String syllabusText = '',
  }) {
    final validQuestions = questions
        .where((q) => !q.needsReview && q.text.trim().isNotEmpty)
        .toList();
    final pyqDocs = documents
        .where(
          (d) =>
              d.category == ExamDocCategory.previousYearPaper &&
              d.stage == DocProcessingStage.completed,
        )
        .toList();

    final years = <int>{
      for (final d in pyqDocs)
        if (d.inferredYear != null) d.inferredYear!,
      for (final q in validQuestions)
        if (q.examYear != null) q.examYear!,
    }.toList()..sort();

    // 1. Topic & Chapter Frequency + Marks Distribution
    final byTopic = <String, List<ExtractedExamQuestion>>{};
    final chapterMarks = <String, int>{};
    final sectionMarks = <String, int>{};
    final typeDist = <String, int>{};

    for (final q in validQuestions) {
      byTopic.putIfAbsent(q.topic, () => []).add(q);
      chapterMarks[q.chapter] = (chapterMarks[q.chapter] ?? 0) + q.marks;
      sectionMarks[q.section] = (sectionMarks[q.section] ?? 0) + q.marks;
      typeDist[q.type.label] = (typeDist[q.type.label] ?? 0) + 1;
    }

    final latestYear = years.isNotEmpty ? years.last : null;
    final topicStats = <TopicTrendStat>[];
    for (final entry in byTopic.entries) {
      final list = entry.value;
      final topicYears = <int>{
        for (final q in list)
          if (q.examYear != null) q.examYear!,
      }.toList()..sort();
      final totalM = list.fold<int>(0, (s, q) => s + q.marks);
      final recent = topicYears.isNotEmpty ? topicYears.last : null;

      String trend = 'Consistent';
      if (topicYears.length >= 3 || list.length >= 4) {
        trend = 'Consistently High-Yield';
      } else if (latestYear != null &&
          recent != null &&
          recent < latestYear - 1) {
        trend = 'Not Recently Tested';
      } else if (latestYear != null && recent == latestYear) {
        trend = 'Active / Recent';
      }

      topicStats.add(
        TopicTrendStat(
          topic: entry.key,
          chapter: list.first.chapter,
          appearances: list.length,
          yearsAppeared: topicYears,
          totalMarks: totalM,
          averageMarks: list.isEmpty ? 0.0 : totalM / list.length,
          mostRecentYear: recent,
          trendLabel: trend,
          commonFormats: list.map((q) => q.type).toSet().toList(),
          sourceRefs: list
              .map(
                (q) => QuestionSourceRef(
                  docId: q.docId,
                  docFilename: q.docFilename,
                  pageNumber: q.pageNumber,
                  examYear: q.examYear,
                  questionNumber: q.questionNumber,
                ),
              )
              .toList(),
        ),
      );
    }
    topicStats.sort((a, b) {
      final yrCmp = b.yearsAppeared.length.compareTo(a.yearsAppeared.length);
      if (yrCmp != 0) return yrCmp;
      final appCmp = b.appearances.compareTo(a.appearances);
      if (appCmp != 0) return appCmp;
      return b.totalMarks.compareTo(a.totalMarks);
    });

    // 2. Repeated Question & Concept Clustering
    final clusters = <List<ExtractedExamQuestion>>[];
    for (final q in validQuestions) {
      final tokens = _contentTokens(q.text);
      var placed = false;
      for (final cluster in clusters) {
        final rep = cluster.first;
        if (rep.topic == q.topic &&
            _jaccard(tokens, _contentTokens(rep.text)) >= 0.34) {
          cluster.add(q);
          placed = true;
          break;
        }
      }
      if (!placed) {
        clusters.add([q]);
      }
    }

    final repeatedClusters = clusters.where((c) => c.length >= 2).map((c) {
      final yrs = <int>{
        for (final q in c)
          if (q.examYear != null) q.examYear!,
      }.toList()..sort();
      return RepeatedQuestionCluster(
        canonicalConcept: c.first.topic,
        representativeQuestion: c.first.text,
        occurrences: c.length,
        yearsAppeared: yrs,
        totalMarks: c.fold<int>(0, (s, q) => s + q.marks),
        questionTypes: c.map((q) => q.type).toSet().toList(),
        sourceRefs: c
            .map(
              (q) => QuestionSourceRef(
                docId: q.docId,
                docFilename: q.docFilename,
                pageNumber: q.pageNumber,
                examYear: q.examYear,
                questionNumber: q.questionNumber,
              ),
            )
            .toList(),
      );
    }).toList()..sort((a, b) => b.occurrences.compareTo(a.occurrences));

    // 3. Identify official syllabus topics not yet represented in uploaded PYQs
    final syllabusTopics = _extractSyllabusTopics(documents, syllabusText);
    final coveredLower = topicStats.map((t) => t.topic.toLowerCase()).toSet();
    final allQuestionTextLower = validQuestions
        .map((q) => q.text.toLowerCase())
        .join(' ');
    final uncovered = syllabusTopics.where((st) {
      final low = st.toLowerCase();
      if (coveredLower.any((c) => c.contains(low) || low.contains(c))) {
        return false;
      }
      final keyWords = _contentTokens(low);
      if (keyWords.isEmpty) return false;
      final hits = keyWords.where(allQuestionTextLower.contains).length;
      return hits < math.max(1, (keyWords.length * 0.5).ceil());
    }).toList();

    return HistoricalAnalysisReport(
      analyzedAt: DateTime.now(),
      totalPapers: pyqDocs.length,
      yearsCovered: years,
      totalQuestions: validQuestions.length,
      repeatedClusters: repeatedClusters,
      topicStats: topicStats,
      chapterMarks: chapterMarks,
      sectionMarks: sectionMarks,
      typeDistribution: typeDist,
      uncoveredSyllabusTopics: uncovered,
    );
  }

  /// Evidence-based probable question prediction (never invents fake confidence %).
  List<ProbableQuestion> predictProbableQuestions({
    required HistoricalAnalysisReport analysis,
    required List<ExtractedExamQuestion> questions,
  }) {
    final results = <ProbableQuestion>[];
    final seenNormalized = <String>{};
    final totalPapers = math.max(1, analysis.totalPapers);

    // 1. Promote repeated concept clusters first (Strongest Historical Evidence)
    for (final cluster in analysis.repeatedClusters) {
      final norm = cluster.representativeQuestion.toLowerCase().trim();
      if (seenNormalized.contains(norm)) continue;
      final sourceQuestion = _findSourceQuestion(
        cluster.sourceRefs,
        questions,
        preferredText: cluster.representativeQuestion,
      );
      if (sourceQuestion == null) continue;
      seenNormalized.add(norm);
      final yearRatio = cluster.yearsAppeared.length / totalPapers;
      final priority = (cluster.occurrences >= 3 || yearRatio >= 0.5)
          ? HistoricalPriority.veryHigh
          : HistoricalPriority.high;
      final evidence = cluster.occurrences >= 3
          ? EvidenceLevel.strong
          : EvidenceLevel.moderate;
      results.add(
        ProbableQuestion(
          id: _uuid.v4(),
          question: cluster.representativeQuestion,
          chapter: _chapterForTopic(cluster.canonicalConcept),
          topic: cluster.canonicalConcept,
          suggestedMarks: sourceQuestion.marks,
          type: cluster.questionTypes.first,
          priority: priority,
          evidenceLevel: evidence,
          origin: cluster.occurrences >= 3
              ? QuestionOrigin.exactHistorical
              : QuestionOrigin.adaptedHistorical,
          reason:
              'Appeared ${cluster.occurrences} times across ${cluster.yearsAppeared.isEmpty ? "uploaded papers" : "${cluster.yearsAppeared.length} of $totalPapers exam years (${cluster.yearsAppeared.join(', ')})"} for ${cluster.totalMarks} cumulative marks.',
          relatedHistoricalQuestions: [cluster.representativeQuestion],
          yearsAppeared: cluster.yearsAppeared,
          sourceRefs: cluster.sourceRefs,
        ),
      );
    }

    // 2. High-weight topic questions not already in repeated clusters
    for (final stat in analysis.topicStats) {
      final matching =
          questions
              .where(
                (q) => !q.needsReview && q.marks > 0 && q.topic == stat.topic,
              )
              .toList()
            ..sort((a, b) => b.marks.compareTo(a.marks));
      for (final q in matching.take(2)) {
        final norm = q.text.toLowerCase().trim();
        if (!seenNormalized.add(norm)) continue;
        final priority = stat.appearances >= 3
            ? HistoricalPriority.high
            : stat.appearances >= 2
            ? HistoricalPriority.moderate
            : HistoricalPriority.lower;
        final evidence = stat.yearsAppeared.length >= 2
            ? EvidenceLevel.moderate
            : EvidenceLevel.limited;

        results.add(
          ProbableQuestion(
            id: _uuid.v4(),
            question: q.text,
            chapter: q.chapter,
            topic: q.topic,
            suggestedMarks: q.marks,
            type: q.type,
            priority: priority,
            evidenceLevel: evidence,
            origin: QuestionOrigin.adaptedHistorical,
            reason:
                '${stat.topic} appeared ${stat.appearances} time(s) (${stat.totalMarks} total marks; ${stat.trendLabel}).',
            relatedHistoricalQuestions: [q.text],
            yearsAppeared: stat.yearsAppeared,
            sourceRefs: [
              QuestionSourceRef(
                docId: q.docId,
                docFilename: q.docFilename,
                pageNumber: q.pageNumber,
                examYear: q.examYear,
                questionNumber: q.questionNumber,
              ),
            ],
          ),
        );
      }
    }

    return results;
  }

  /// Assembles source-only practice papers with traceable marks and citations.
  ///
  /// Strictly enforces the testing-phase limit of 2 question papers per day!
  Future<List<GeneratedExamPaper>> generatePapers({
    required ExamIntelligenceProject project,
    required List<PaperStrategy> strategies,
    DateTime? nowOverride,
  }) async {
    if (strategies.isEmpty) {
      throw ArgumentError('Select at least one paper strategy to generate.');
    }

    final remaining = _repo.remainingPapersToday(nowOverride);
    if (remaining <= 0 || strategies.length > remaining) {
      throw StateError(
        '${ExamIntelligenceRepository.testingPhaseNotice} '
        'You have $remaining paper${remaining == 1 ? '' : 's'} remaining today.',
      );
    }

    final analysis =
        project.analysis ??
        analyzeHistory(
          documents: project.documents,
          questions: project.extractedQuestions,
          syllabusText: project.syllabusText,
        );
    final probable = project.probableQuestions.isNotEmpty
        ? project.probableQuestions
        : predictProbableQuestions(
            analysis: analysis,
            questions: project.extractedQuestions,
          );

    final generated = <GeneratedExamPaper>[];
    final usedAcrossBatch = <String>{};
    final existingCount = project.generatedPapers.length;

    for (var i = 0; i < strategies.length; i++) {
      final strategy = strategies[i];
      final paperNum = existingCount + i + 1;

      final built = _composeSinglePaper(
        project: project,
        strategy: strategy,
        paperIndex: paperNum,
        probable: probable,
        extracted: project.extractedQuestions,
        usedAcrossBatch: usedAcrossBatch,
      );
      generated.add(built);
    }

    await _repo.recordGeneratedPapers(generated.length, nowOverride);
    return generated;
  }

  GeneratedExamPaper _composeSinglePaper({
    required ExamIntelligenceProject project,
    required PaperStrategy strategy,
    required int paperIndex,
    required List<ProbableQuestion> probable,
    required List<ExtractedExamQuestion> extracted,
    required Set<String> usedAcrossBatch,
  }) {
    final targetMarks = project.totalMarks.clamp(20, 200);
    final targetQuestionCount = (targetMarks / 5).ceil().clamp(1, 40);

    // Keep every prompt traceable to an extracted question with explicit marks.
    final pool = List<ProbableQuestion>.from(
      probable.where((question) => question.sourceRefs.isNotEmpty),
    );
    for (final question in extracted) {
      if (question.needsReview || question.marks <= 0) continue;
      if (pool.any(
        (candidate) =>
            candidate.question.trim().toLowerCase() ==
            question.text.trim().toLowerCase(),
      )) {
        continue;
      }
      pool.add(
        ProbableQuestion(
          id: question.id,
          question: question.text,
          chapter: question.chapter,
          topic: question.topic,
          suggestedMarks: question.marks,
          type: question.type,
          priority: HistoricalPriority.lower,
          evidenceLevel: EvidenceLevel.limited,
          origin: QuestionOrigin.exactHistorical,
          reason: 'Extracted directly from an uploaded previous-year paper.',
          relatedHistoricalQuestions: [question.text],
          yearsAppeared: [if (question.examYear != null) question.examYear!],
          sourceRefs: [
            QuestionSourceRef(
              docId: question.docId,
              docFilename: question.docFilename,
              pageNumber: question.pageNumber,
              examYear: question.examYear,
              questionNumber: question.questionNumber,
            ),
          ],
        ),
      );
    }
    if (pool.isEmpty) {
      throw StateError(
        'No source-backed questions with explicit marks were found. Upload a readable previous-year paper with numbered questions and visible marks.',
      );
    }
    switch (strategy) {
      case PaperStrategy.highPriorityPredicted:
        pool.sort((a, b) => a.priority.index.compareTo(b.priority.index));
        break;
      case PaperStrategy.historicalPattern:
        pool.sort(
          (a, b) => b.yearsAppeared.length.compareTo(a.yearsAppeared.length),
        );
        break;
      case PaperStrategy.conceptualUnderstanding:
        pool.sort((a, b) {
          final aScore =
              (a.type == ExamQuestionType.explainWithReasons ||
                  a.type == ExamQuestionType.reactionMechanism)
              ? 0
              : 1;
          final bScore =
              (b.type == ExamQuestionType.explainWithReasons ||
                  b.type == ExamQuestionType.reactionMechanism)
              ? 0
              : 1;
          return aScore.compareTo(bScore);
        });
        break;
      case PaperStrategy.completeSyllabus:
        pool.sort((a, b) {
          return a.yearsAppeared.length.compareTo(b.yearsAppeared.length);
        });
        break;
      case PaperStrategy.advancedChallenging:
        pool.sort((a, b) => b.suggestedMarks.compareTo(a.suggestedMarks));
        break;
      case PaperStrategy.comprehensiveMock:
        pool.shuffle(math.Random(paperIndex * 97 + 13));
        break;
    }

    final questions = <GeneratedExamQuestion>[];
    final usedInPaper = <String>{};
    var qCounter = 1;

    GeneratedExamQuestion? pickQuestion() {
      ProbableQuestion? chosen;
      final currentMarks = questions.fold<int>(
        0,
        (sum, question) => sum + question.marks,
      );
      // Prefer unused across batch first for genuine cross-paper variety
      for (final p in pool) {
        final key = p.question.toLowerCase();
        final source = _findSourceQuestion(
          p.sourceRefs,
          extracted,
          preferredText: p.question,
        );
        if (!usedInPaper.contains(key) &&
            !usedAcrossBatch.contains(key) &&
            source != null &&
            currentMarks + source.marks <= targetMarks) {
          chosen = p;
          break;
        }
      }
      // Reuse a source question across papers, but never duplicate it within one.
      if (chosen == null) {
        for (final p in pool) {
          final key = p.question.toLowerCase();
          final source = _findSourceQuestion(
            p.sourceRefs,
            extracted,
            preferredText: p.question,
          );
          if (!usedInPaper.contains(key) &&
              source != null &&
              currentMarks + source.marks <= targetMarks) {
            chosen = p;
            break;
          }
        }
      }
      if (chosen == null) return null;
      final sourceQuestion = _findSourceQuestion(
        chosen.sourceRefs,
        extracted,
        preferredText: chosen.question,
      );
      if (sourceQuestion == null) return null;

      final rawKey = chosen.question.toLowerCase();
      usedInPaper.add(rawKey);
      usedAcrossBatch.add(rawKey);

      final item = GeneratedExamQuestion(
        number: 'Q$qCounter',
        section: sourceQuestion.section,
        question: sourceQuestion.text,
        marks: sourceQuestion.marks,
        type: sourceQuestion.type,
        topic: sourceQuestion.topic,
        origin: chosen.origin,
        suggestedAnswer: '',
        markingScheme: const [],
        equations: sourceQuestion.equations,
        sourceRefs: chosen.sourceRefs,
      );
      qCounter++;
      return item;
    }

    for (var i = 0; i < targetQuestionCount; i++) {
      final question = pickQuestion();
      if (question == null) break;
      questions.add(question);
    }
    if (questions.isEmpty) {
      throw StateError(
        'No verified source question fits the requested paper marks. Check the extracted marks or adjust the project total.',
      );
    }

    final actualMarks = questions.fold<int>(
      0,
      (sum, question) => sum + question.marks,
    );
    final assumptions = <String>[
      'Questions, wording, marks, and section labels are copied from uploaded sources; no filler questions or choices were synthesized.',
      'This paper contains $actualMarks source-backed marks against the requested $targetMarks-mark target.',
      'No verified answer-key excerpts were matched, so automatic scoring is disabled and answers require manual review.',
    ];

    return GeneratedExamPaper(
      id: _uuid.v4(),
      projectId: project.id,
      paperIndex: paperIndex,
      strategy: strategy,
      title: '${strategy.code} — ${strategy.title}',
      university: project.university.isEmpty
          ? '${project.degree} · ${project.semester}'
          : project.university,
      subject: project.subject,
      totalMarks: actualMarks,
      durationMinutes: project.durationMinutes,
      instructions: [
        'Question wording, section labels, and marks are taken from the cited uploaded papers.',
        'This source-only practice paper contains $actualMarks marks. The requested target was $targetMarks marks; no questions were invented to fill any gap.',
        'No source-verified answer key is available in this paper. Review responses manually against official course materials.',
        'Historical frequency is evidence of past appearances only and does not guarantee future exam questions.',
      ],
      questions: questions,
      generatedAt: DateTime.now(),
      modelUsed: 'source-only',
      inferredAssumptions: assumptions,
    );
  }

  /// Evaluates a student's interactive exam attempt against each question's rubric.
  ExamAttemptRecord evaluateAttempt({
    required ExamIntelligenceProject project,
    required GeneratedExamPaper paper,
    required Map<String, String> answers,
    required DateTime startedAt,
    required int durationSeconds,
  }) {
    final scores = <String, double>{};
    final topicEarned = <String, double>{};
    final topicMax = <String, double>{};
    var totalEarned = 0.0;
    final unscoredQuestions = <String>[];

    for (final q in paper.questions) {
      if (q.suggestedAnswer.trim().isEmpty || q.answerSourceRefs.isEmpty) {
        unscoredQuestions.add(q.number);
        continue;
      }
      final studentText = (answers[q.number] ?? '').trim();
      final keyTokens = _contentTokens(q.suggestedAnswer);
      final studentTokens = _contentTokens(studentText);

      double earned = 0.0;
      if (studentText.isNotEmpty) {
        final overlap = keyTokens.isEmpty
            ? 0.0
            : keyTokens.where(studentTokens.contains).length /
                  math.min(12, keyTokens.length);
        final lengthFactor = (studentText.length / (q.marks * 28.0)).clamp(
          0.15,
          1.0,
        );
        final ratio = ((overlap * 0.72) + (lengthFactor * 0.28)).clamp(
          0.0,
          1.0,
        );
        // Round to nearest 0.5 mark
        earned = ((q.marks * ratio) * 2).round() / 2.0;
      }

      scores[q.number] = earned;
      totalEarned += earned;
      topicEarned[q.topic] = (topicEarned[q.topic] ?? 0) + earned;
      topicMax[q.topic] = (topicMax[q.topic] ?? 0) + q.marks;
    }

    final weakTopics = <String>[];
    for (final entry in topicMax.entries) {
      final ratio = entry.value > 0
          ? (topicEarned[entry.key] ?? 0) / entry.value
          : 0.0;
      if (ratio < 0.6) {
        weakTopics.add(entry.key);
      }
    }

    final recommended = scores.isEmpty
        ? [
            'No source-verified answer key is available; manual grading is required.',
          ]
        : weakTopics.isEmpty
        ? ['Review your work against your course rubric and official materials.']
        : weakTopics
              .map(
                (t) =>
                    'Revise $t mechanisms, key formulas & past PYQ variations.',
              )
              .toList();

    return ExamAttemptRecord(
      id: _uuid.v4(),
      projectId: project.id,
      paperId: paper.id,
      paperTitle: paper.title,
      startedAt: startedAt,
      submittedAt: DateTime.now(),
      durationSeconds: durationSeconds,
      answers: Map<String, String>.from(answers),
      questionScores: scores,
      totalEstimatedMarks: totalEarned,
      maxMarks: topicMax.values.fold<int>(
        0,
        (sum, marks) => sum + marks.toInt(),
      ),
      unscoredQuestions: unscoredQuestions,
      weakTopics: weakTopics,
      recommendedRevision: recommended,
    );
  }

  // --- Helpers ---

  ExtractedExamQuestion? _findSourceQuestion(
    List<QuestionSourceRef> sourceRefs,
    List<ExtractedExamQuestion> extracted, {
    String? preferredText,
  }) {
    for (final sourceRef in sourceRefs) {
      for (final question in extracted) {
        if (!question.needsReview &&
            question.marks > 0 &&
            question.docId == sourceRef.docId &&
            question.questionNumber == sourceRef.questionNumber) {
          return question;
        }
      }
    }
    if (preferredText != null) {
      for (final question in extracted) {
        if (!question.needsReview &&
            question.marks > 0 &&
            question.text.trim().toLowerCase() ==
                preferredText.trim().toLowerCase()) {
          return question;
        }
      }
    }
    return null;
  }

  int? _inferYear(String input) {
    final m = RegExp(r'\b(20[1-2]\d)\b').firstMatch(input);
    return m != null ? int.tryParse(m.group(1)!) : null;
  }

  int _extractMarks(String text) {
    final patterns = [
      RegExp(r'\[\s*(\d{1,2})\s*(?:marks?|m)?\s*\]', caseSensitive: false),
      RegExp(r'\(\s*(\d{1,2})\s*(?:marks?|m)\s*\)', caseSensitive: false),
      RegExp(r'(\d{1,2})\s*marks?\b', caseSensitive: false),
      RegExp(r'\(\s*(\d{1,2})\s*\)\s*$'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null) {
        final v = int.tryParse(m.group(1)!);
        if (v != null && v >= 1 && v <= 25) return v;
      }
    }
    return 0;
  }

  String _stripTrailingMarksTag(String text) {
    return text
        .replaceAll(
          RegExp(
            r'\s*[\[\(]\s*\d{1,2}\s*(?:marks?|m)?\s*[\]\)]\s*$',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
  }

  (String chapter, String topic, List<String> concepts) _classifyChemistryTopic(
    String text,
  ) {
    final lower = text.toLowerCase();
    String bestTopic = 'Core Chemistry Concepts';
    String bestChapter = 'General Chemistry';
    var bestHits = 0;
    final matchedConcepts = <String>[];

    for (final entry in _chemistryTaxonomy.entries) {
      var hits = 0;
      for (final kw in entry.value.$2) {
        if (lower.contains(kw)) {
          hits++;
          matchedConcepts.add(kw);
        }
      }
      if (hits > bestHits) {
        bestHits = hits;
        bestTopic = entry.key;
        bestChapter = entry.value.$1;
      }
    }
    return (bestChapter, bestTopic, matchedConcepts.take(5).toList());
  }

  String _chapterForTopic(String topic) {
    return _chemistryTaxonomy[topic]?.$1 ?? 'Core Chemistry';
  }

  ExamQuestionType _classifyQuestionType(String text, int marks) {
    final l = text.toLowerCase();
    if (l.contains('mechanism') || l.contains('curved arrow')) {
      return ExamQuestionType.reactionMechanism;
    }
    if (l.contains('calculate') ||
        l.contains('compute') ||
        l.contains('determine the value') ||
        l.contains('mol/l') ||
        l.contains('kj/mol')) {
      return ExamQuestionType.numerical;
    }
    if (l.contains('derive') || l.contains('show that')) {
      return ExamQuestionType.derivation;
    }
    if (l.contains('why') ||
        l.contains('account for') ||
        l.contains('give reason')) {
      return ExamQuestionType.explainWithReasons;
    }
    if (l.contains('diagram') || l.contains('sketch') || l.contains('draw')) {
      return ExamQuestionType.diagramBased;
    }
    if (l.contains('___') || l.contains('fill in the blank')) {
      return ExamQuestionType.fillInBlank;
    }
    if (marks <= 2) return ExamQuestionType.veryShort;
    if (marks >= 8) return ExamQuestionType.longAnswer;
    return ExamQuestionType.shortAnswer;
  }

  List<String> _extractEquations(String text) {
    final matches = RegExp(
      r'[A-Z][a-z]?\d*(?:\([A-Za-z0-9]+\)\d*)?\s*(?:\+|->|→|⇌|=)\s*[^\.;\n]{3,40}',
    ).allMatches(text);
    return matches.map((m) => m.group(0)!.trim()).take(3).toList();
  }

  List<String> _extractSyllabusTopics(
    List<ExamDocument> documents,
    String syllabusText,
  ) {
    final buf = StringBuffer(syllabusText);
    for (final d in documents.where(
      (d) => d.category == ExamDocCategory.syllabus,
    )) {
      buf.writeln('\n${d.extractedPageTexts.values.join('\n')}');
    }
    final raw = buf.toString();
    if (raw.trim().isEmpty) return const [];
    return raw
        .split(RegExp(r'[\r\n;•]+'))
        .map(
          (s) => s
              .replaceFirst(
                RegExp(
                  r'^(unit|chapter|module|\d+)[\s\.\-:]+',
                  caseSensitive: false,
                ),
                '',
              )
              .trim(),
        )
        .where((s) => s.length >= 6 && s.length <= 75)
        .toSet()
        .take(24)
        .toList();
  }

  Set<String> _contentTokens(String text) {
    const stop = {
      'the',
      'and',
      'for',
      'with',
      'that',
      'this',
      'from',
      'what',
      'explain',
      'discuss',
      'write',
      'short',
      'note',
      'notes',
      'define',
      'give',
      'using',
      'into',
      'about',
      'between',
      'which',
      'their',
      'where',
      'when',
      'does',
    };
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\+\-\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && !stop.contains(w))
        .toSet();
  }

  double _jaccard(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    final inter = a.intersection(b).length;
    final union = a.union(b).length;
    return union == 0 ? 0.0 : inter / union;
  }
}
