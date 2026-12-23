import 'spectroscopy_service.dart';

enum IsomerMatchStatus {
  bestMatch,
  supported,
  possible,
  ruledOut,
}

class IsomerEntry {
  const IsomerEntry({
    required this.name,
    required this.iupac,
    required this.formula,
    required this.smiles,
    required this.functionalClass,
    required this.isomerType,
    required this.protonSignals,
    required this.carbonCount,
    required this.keyIr,
    required this.keyProtonShifts,
    required this.keyCarbonShifts,
    required this.keyMsFragments,
    required this.diagnosticNote,
    this.stereochemistryNote,
    this.hasOhOrNh = false,
    this.hasCarbonyl = false,
    this.isAldehyde = false,
    this.isCarboxylicAcid = false,
    this.isAromatic = false,
    this.isAlkene = false,
  });

  final String name;
  final String iupac;
  final String formula;
  final String smiles;
  final String functionalClass;
  final String isomerType; // Functional, Positional, Chain, Metamer, Ring-Chain
  final int protonSignals;
  final int carbonCount;
  final List<double> keyIr;
  final List<double> keyProtonShifts;
  final List<double> keyCarbonShifts;
  final List<int> keyMsFragments;
  final String diagnosticNote;
  final String? stereochemistryNote;
  final bool hasOhOrNh;
  final bool hasCarbonyl;
  final bool isAldehyde;
  final bool isCarboxylicAcid;
  final bool isAromatic;
  final bool isAlkene;
}

class RankedIsomerResult {
  const RankedIsomerResult({
    required this.entry,
    required this.scorePercent,
    required this.status,
    required this.matchedEvidence,
    required this.eliminatingEvidence,
  });

  final IsomerEntry entry;
  final int scorePercent;
  final IsomerMatchStatus status;
  final List<String> matchedEvidence;
  final List<String> eliminatingEvidence;
}

class SpectralContradiction {
  const SpectralContradiction({
    required this.title,
    required this.detail,
    required this.isHardConflict,
  });

  final String title;
  final String detail;
  final bool isHardConflict;
}

class IsomerAnalysisReport {
  const IsomerAnalysisReport({
    required this.normalizedFormula,
    required this.isValidFormula,
    required this.dbe,
    required this.nominalMass,
    required this.nitrogenRuleSummary,
    required this.isotopePatternNote,
    required this.contradictions,
    required this.rankedIsomers,
    required this.allowedFunctionalFamilies,
    required this.hasSpectralInputs,
  });

  final String normalizedFormula;
  final bool isValidFormula;
  final double dbe;
  final int nominalMass;
  final String nitrogenRuleSummary;
  final String? isotopePatternNote;
  final List<SpectralContradiction> contradictions;
  final List<RankedIsomerResult> rankedIsomers;
  final List<String> allowedFunctionalFamilies;
  final bool hasSpectralInputs;

  bool get hasHardContradiction =>
      contradictions.any((c) => c.isHardConflict);
}

/// Deterministic, zero-hallucination isomer enumeration, spectral contradiction
/// detection, and evidence-based isomer ranking engine for ChemBuddy.
class SpectroscopyIsomerEngine {
  static String normalizeFormulaKey(ParsedFormula f) {
    final buf = StringBuffer();
    void add(String sym, int count) {
      if (count == 1) {
        buf.write(sym);
      } else if (count > 1) {
        buf.write('$sym$count');
      }
    }

    add('C', f.carbons);
    add('H', f.hydrogens);
    add('Br', f.bromines);
    add('Cl', f.chlorines);
    add('F', f.fluorines);
    add('I', f.iodines);
    add('N', f.nitrogens);
    add('O', f.oxygens);
    add('P', f.phosphoruses);
    add('S', f.sulfurs);
    return buf.toString();
  }

  static int nominalMonoisotopicMass(ParsedFormula f) {
    return f.carbons * 12 +
        f.hydrogens * 1 +
        f.nitrogens * 14 +
        f.oxygens * 16 +
        f.fluorines * 19 +
        f.phosphoruses * 31 +
        f.sulfurs * 32 +
        f.chlorines * 35 +
        f.bromines * 79 +
        f.iodines * 127;
  }

  /// Runs a strictly deterministic, zero-hallucination isomer & contradiction analysis.
  static IsomerAnalysisReport analyze({
    required String rawFormula,
    List<double> irPeaks = const [],
    List<double> protonPeaks = const [],
    List<double> carbonPeaks = const [],
    List<double> msPeaks = const [],
  }) {
    final parsed = SpectroscopyService.parseFormula(rawFormula);
    if (!parsed.isValid) {
      return IsomerAnalysisReport(
        normalizedFormula: rawFormula.trim(),
        isValidFormula: false,
        dbe: 0,
        nominalMass: 0,
        nitrogenRuleSummary: 'Enter a valid neutral organic formula first.',
        isotopePatternNote: null,
        contradictions: const [],
        rankedIsomers: const [],
        allowedFunctionalFamilies: const [],
        hasSpectralInputs: false,
      );
    }

    final key = normalizeFormulaKey(parsed);
    final nominalM = nominalMonoisotopicMass(parsed);
    final hasInputs = irPeaks.isNotEmpty ||
        protonPeaks.isNotEmpty ||
        carbonPeaks.isNotEmpty ||
        msPeaks.isNotEmpty;

    final nRule = parsed.nitrogens.isOdd
        ? 'Nitrogen Rule: Odd N (${parsed.nitrogens}) → Odd nominal M⁺ ($nominalM Da).'
        : 'Nitrogen Rule: Even N (${parsed.nitrogens}) → Even nominal M⁺ ($nominalM Da).';

    String? isotopeNote;
    if (parsed.bromines == 1 && parsed.chlorines == 0) {
      isotopeNote = '1 Br atom: Expect diagnostic M⁺ : (M+2)⁺ ≈ 1 : 1 doublet at m/z $nominalM & ${nominalM + 2}.';
    } else if (parsed.chlorines == 1 && parsed.bromines == 0) {
      isotopeNote = '1 Cl atom: Expect diagnostic M⁺ : (M+2)⁺ ≈ 3 : 1 doublet at m/z $nominalM & ${nominalM + 2}.';
    } else if (parsed.bromines >= 2 || parsed.chlorines >= 2) {
      isotopeNote = 'Multiple halogens (${parsed.chlorines} Cl, ${parsed.bromines} Br): Expect characteristic M, M+2, M+4 isotope cluster.';
    }

    final contradictions = _detectContradictions(
      parsed: parsed,
      nominalM: nominalM,
      irPeaks: irPeaks,
      protonPeaks: protonPeaks,
      carbonPeaks: carbonPeaks,
      msPeaks: msPeaks,
    );

    final allowedFamilies = _allowedFamilies(parsed);
    final rawIsomers = _isomerAtlas[key] ?? const <IsomerEntry>[];

    final ranked = <RankedIsomerResult>[];
    for (final entry in rawIsomers) {
      ranked.add(
        _scoreIsomer(
          entry: entry,
          irPeaks: irPeaks,
          protonPeaks: protonPeaks,
          carbonPeaks: carbonPeaks,
          msPeaks: msPeaks,
          hasInputs: hasInputs,
        ),
      );
    }

    ranked.sort((a, b) {
      final statusCmp = a.status.index.compareTo(b.status.index);
      if (statusCmp != 0) return statusCmp;
      return b.scorePercent.compareTo(a.scorePercent);
    });

    // Promote single top winner to bestMatch only when evidence is clean & clear
    if (hasInputs &&
        !contradictions.any((c) => c.isHardConflict) &&
        ranked.isNotEmpty &&
        ranked.first.status == IsomerMatchStatus.supported &&
        (ranked.length == 1 ||
            ranked.first.scorePercent - ranked[1].scorePercent >= 12)) {
      final top = ranked.first;
      ranked[0] = RankedIsomerResult(
        entry: top.entry,
        scorePercent: top.scorePercent,
        status: IsomerMatchStatus.bestMatch,
        matchedEvidence: top.matchedEvidence,
        eliminatingEvidence: top.eliminatingEvidence,
      );
    }

    return IsomerAnalysisReport(
      normalizedFormula: key,
      isValidFormula: true,
      dbe: parsed.dbe,
      nominalMass: nominalM,
      nitrogenRuleSummary: nRule,
      isotopePatternNote: isotopeNote,
      contradictions: contradictions,
      rankedIsomers: ranked,
      allowedFunctionalFamilies: allowedFamilies,
      hasSpectralInputs: hasInputs,
    );
  }

  static List<SpectralContradiction> _detectContradictions({
    required ParsedFormula parsed,
    required int nominalM,
    required List<double> irPeaks,
    required List<double> protonPeaks,
    required List<double> carbonPeaks,
    required List<double> msPeaks,
  }) {
    final issues = <SpectralContradiction>[];

    final hasIrCarbonyl = irPeaks.any((v) => v >= 1660 && v <= 1785);
    final hasC13Carbonyl = carbonPeaks.any((v) => v >= 162 && v <= 220);
    if ((hasIrCarbonyl || hasC13Carbonyl) && (parsed.oxygens == 0 || parsed.dbe < 1)) {
      issues.add(
        SpectralContradiction(
          title: 'Carbonyl Peak Conflicts with Formula',
          detail:
              'Entered carbonyl signal (${hasIrCarbonyl ? "IR 1660–1785 cm⁻¹" : "¹³C 162–220 ppm"}) is impossible for ${normalizeFormulaKey(parsed)} (O = ${parsed.oxygens}, DBE = ${parsed.dbe.toStringAsFixed(1)}).',
          isHardConflict: true,
        ),
      );
    }

    final hasIrOhNh = irPeaks.any((v) => v >= 3200 && v <= 3650);
    if (hasIrOhNh && parsed.oxygens == 0 && parsed.nitrogens == 0 && parsed.dbe < 2) {
      issues.add(
        SpectralContradiction(
          title: 'O–H / N–H Band Without O or N',
          detail:
              'IR band in 3200–3650 cm⁻¹ cannot be O–H or N–H because the formula contains 0 O and 0 N (and DBE < 2 excludes terminal alkyne ≡C–H).',
          isHardConflict: true,
        ),
      );
    }

    final hasAromaticH = protonPeaks.any((v) => v >= 6.6 && v <= 8.6);
    if (hasAromaticH && (parsed.dbe < 4 || parsed.carbons < 5)) {
      issues.add(
        SpectralContradiction(
          title: 'Aromatic ¹H Signal Impossible for DBE',
          detail:
              'Aromatic protons (6.6–8.6 ppm) require a ring with DBE ≥ 4 (benzene ring), but ${normalizeFormulaKey(parsed)} has DBE = ${parsed.dbe.toStringAsFixed(1)}.',
          isHardConflict: true,
        ),
      );
    }

    final hasAldehydeH = protonPeaks.any((v) => v >= 9.3 && v <= 10.6);
    if (hasAldehydeH && (parsed.oxygens == 0 || parsed.dbe < 1)) {
      issues.add(
        SpectralContradiction(
          title: 'Aldehyde Proton Impossible',
          detail:
              '¹H signal at 9.3–10.6 ppm indicates –CHO, which requires ≥ 1 O and DBE ≥ 1.',
          isHardConflict: true,
        ),
      );
    }

    final hasAcidH = protonPeaks.any((v) => v >= 10.7 && v <= 13.5);
    if (hasAcidH && (parsed.oxygens < 2 || parsed.dbe < 1)) {
      issues.add(
        SpectralContradiction(
          title: 'Carboxylic Acid Proton Impossible',
          detail:
              '¹H signal above 10.7 ppm indicates –COOH, which requires ≥ 2 O and DBE ≥ 1.',
          isHardConflict: true,
        ),
      );
    }

    if (carbonPeaks.length > parsed.carbons) {
      issues.add(
        SpectralContradiction(
          title: 'Too Many ¹³C NMR Signals',
          detail:
              'Entered ${carbonPeaks.length} ¹³C signals, but ${normalizeFormulaKey(parsed)} has only ${parsed.carbons} carbons total (cannot exceed C count for a pure isomer).',
          isHardConflict: true,
        ),
      );
    }

    if (msPeaks.isNotEmpty) {
      final maxMs = msPeaks.reduce((a, b) => a > b ? a : b);
      final maxAllowedM = nominalM + (parsed.bromines + parsed.chlorines) * 2 + 2;
      if (maxMs > maxAllowedM + 1.5) {
        issues.add(
          SpectralContradiction(
            title: 'MS Peak Exceeds Molecular Ion M⁺',
            detail:
                'Highest MS peak (m/z ${maxMs.toStringAsFixed(0)}) exceeds calculated M⁺ ($nominalM Da) for ${normalizeFormulaKey(parsed)}.',
            isHardConflict: true,
          ),
        );
      }
    }

    return issues;
  }

  static List<String> _allowedFamilies(ParsedFormula f) {
    final families = <String>[];
    if (f.dbe == 0) {
      if (f.oxygens == 1) families.addAll(['Alcohols (1°/2°/3°)', 'Ethers']);
      if (f.oxygens >= 2) families.addAll(['Diols', 'Acetals / Polyethers']);
      if (f.halogens > 0) families.add('Alkyl Halides');
      if (f.nitrogens > 0) families.add('Amines (1°/2°/3°)');
      if (f.oxygens == 0 && f.nitrogens == 0 && f.halogens == 0) {
        families.add('Acyclic Alkanes');
      }
    } else if (f.dbe == 1) {
      if (f.oxygens == 1) {
        families.addAll(['Aldehydes', 'Ketones', 'Unsaturated Alcohols/Ethers', 'Cyclic Ethers / Cycloalkanols']);
      } else if (f.oxygens >= 2) {
        families.addAll(['Carboxylic Acids', 'Esters', 'Hydroxyketones / Cyclic Diethers']);
      } else {
        families.addAll(['Alkenes', 'Cycloalkanes']);
      }
    } else if (f.dbe >= 4 && f.carbons >= 6) {
      families.add('Aromatic Ring Derivatives (Benzene core, DBE = 4)');
      if (f.dbe >= 5 && f.oxygens >= 1) {
        families.add('Aromatic Carbonyls (Ketones, Aldehydes, Esters, Acids)');
      }
      if (f.oxygens >= 1) families.add('Phenols / Aryl Ethers / Benzylic Alcohols');
    } else if (f.dbe >= 2) {
      families.addAll(['Alkynes', 'Dienes', 'Bicyclic / Cyclic Unsaturated Systems']);
    }
    return families;
  }

  static RankedIsomerResult _scoreIsomer({
    required IsomerEntry entry,
    required List<double> irPeaks,
    required List<double> protonPeaks,
    required List<double> carbonPeaks,
    required List<double> msPeaks,
    required bool hasInputs,
  }) {
    if (!hasInputs) {
      return RankedIsomerResult(
        entry: entry,
        scorePercent: 50,
        status: IsomerMatchStatus.possible,
        matchedEvidence: [
          'Exact formula match (${entry.formula}) · ${entry.carbonCount} unique ¹³C · ${entry.protonSignals} ¹H signals',
        ],
        eliminatingEvidence: const [],
      );
    }

    int earned = 0;
    int possible = 0;
    final matched = <String>[];
    final eliminated = <String>[];

    // 1. FT-IR checks
    if (irPeaks.isNotEmpty) {
      final hasIrCo = irPeaks.any((v) => v >= 1660 && v <= 1785);
      final hasIrOh = irPeaks.any((v) => v >= 3200 && v <= 3650);
      final hasIrAldCh = irPeaks.any((v) => v >= 2700 && v <= 2840);
      final hasIrAlkene = irPeaks.any((v) => v >= 1620 && v <= 1675);

      possible += 25;
      if (entry.hasCarbonyl && hasIrCo) {
        earned += 25;
        matched.add('IR C=O band matches ${entry.functionalClass}');
      } else if (!entry.hasCarbonyl && hasIrCo) {
        eliminated.add('Ruled out: IR shows strong C=O stretch, absent in ${entry.name}');
      } else if (entry.hasCarbonyl && !hasIrCo) {
        eliminated.add('Ruled out: Expected strong IR C=O band (~1680–1750 cm⁻¹) not entered');
      } else {
        earned += 18;
      }

      if (hasIrOh && entry.hasOhOrNh) {
        possible += 15;
        earned += 15;
        matched.add('IR O–H/N–H stretch matches ${entry.name}');
      } else if (hasIrOh && !entry.hasOhOrNh) {
        possible += 15;
        eliminated.add('Ruled out: IR shows O–H stretch, absent in ${entry.name}');
      } else if (!hasIrOh && entry.hasOhOrNh && irPeaks.length >= 2) {
        possible += 10;
        eliminated.add('Missing expected broad O–H stretch (3200–3600 cm⁻¹)');
      }

      if (hasIrAldCh && entry.isAldehyde) {
        possible += 15;
        earned += 15;
        matched.add('IR Fermi doublet (2720/2820 cm⁻¹) confirms aldehyde –CHO');
      } else if (hasIrAldCh && !entry.isAldehyde) {
        possible += 15;
        eliminated.add('Ruled out: Aldehyde C–H band (2700–2840 cm⁻¹) contradicts ${entry.name}');
      }

      if (hasIrAlkene && entry.isAlkene) {
        possible += 10;
        earned += 10;
        matched.add('IR C=C stretch matches alkene');
      }
    }

    // 2. 1H NMR checks
    if (protonPeaks.isNotEmpty) {
      possible += 30;
      final hasAldH = protonPeaks.any((v) => v >= 9.3 && v <= 10.6);
      final hasAcidH = protonPeaks.any((v) => v >= 10.7 && v <= 13.5);

      if (hasAldH && entry.isAldehyde) {
        earned += 15;
        matched.add('¹H aldehyde proton (9.3–10.6 ppm) confirmed');
      } else if (hasAldH && !entry.isAldehyde) {
        eliminated.add('Ruled out: ¹H aldehyde peak (~9.5–10 ppm) absent in ${entry.name}');
      } else if (!hasAldH && entry.isAldehyde) {
        eliminated.add('Ruled out: Expected aldehyde ¹H peak (9.5–10.1 ppm) missing');
      }

      if (hasAcidH && entry.isCarboxylicAcid) {
        earned += 15;
        matched.add('¹H carboxylic acid proton (>10.7 ppm) confirmed');
      } else if (hasAcidH && !entry.isCarboxylicAcid) {
        eliminated.add('Ruled out: ¹H –COOH peak (>10.7 ppm) absent in ${entry.name}');
      } else if (!hasAcidH && entry.isCarboxylicAcid) {
        eliminated.add('Ruled out: Expected –COOH ¹H peak (11–12.5 ppm) missing');
      }

      // Proximity match of entered 1H shifts to reference shifts
      int hits = 0;
      for (final p in protonPeaks) {
        if (entry.keyProtonShifts.any((ref) => (ref - p).abs() <= 0.45)) {
          hits++;
        }
      }
      final ratio = hits / protonPeaks.length;
      earned += (ratio * 20).round();
      if (hits > 0) {
        matched.add('¹H NMR: $hits/${protonPeaks.length} peaks align within ±0.45 ppm');
      } else {
        eliminated.add('¹H shifts do not align with ${entry.name} (${entry.keyProtonShifts.join(", ")} ppm)');
      }

      // Signal count sanity (allowing slight overlap of aromatic/OH signals)
      if ((protonPeaks.length - entry.protonSignals).abs() >= 3) {
        eliminated.add('¹H signal count differs (${protonPeaks.length} entered vs ${entry.protonSignals} expected)');
      }
    }

    // 3. 13C NMR symmetry & shift checks
    if (carbonPeaks.isNotEmpty) {
      possible += 30;
      final cDiff = (carbonPeaks.length - entry.carbonCount).abs();
      if (cDiff == 0) {
        earned += 18;
        matched.add('Exact ¹³C symmetry match: ${entry.carbonCount} unique carbon environments');
      } else if (cDiff == 1) {
        earned += 8;
        matched.add('Close ¹³C count (${carbonPeaks.length} vs ${entry.carbonCount} expected)');
      } else {
        eliminated.add('Ruled out by symmetry: ${entry.name} has ${entry.carbonCount} unique ¹³C signals (${carbonPeaks.length} entered)');
      }

      int cHits = 0;
      for (final c in carbonPeaks) {
        if (entry.keyCarbonShifts.any((ref) => (ref - c).abs() <= 5.5)) {
          cHits++;
        }
      }
      earned += ((cHits / carbonPeaks.length) * 12).round();
      if (cHits >= (carbonPeaks.length * 0.6).ceil()) {
        matched.add('¹³C shifts align ($cHits/${carbonPeaks.length} within ±5.5 ppm)');
      }
    }

    // 4. Mass Spectrometry diagnostic fragments
    if (msPeaks.isNotEmpty) {
      possible += 20;
      int msHits = 0;
      for (final frag in entry.keyMsFragments) {
        if (msPeaks.any((m) => (m - frag).abs() <= 1.2)) {
          msHits++;
        }
      }
      if (msHits > 0) {
        earned += ((msHits / entry.keyMsFragments.length) * 20).round();
        matched.add('MS fragments match ($msHits/${entry.keyMsFragments.length}: m/z ${entry.keyMsFragments.join(", ")})');
      }
    }

    final rawPct = possible == 0 ? 50 : ((earned / possible) * 100).round().clamp(0, 100);
    final hasHardElim = eliminated.any((e) => e.startsWith('Ruled out'));

    final status = hasHardElim
        ? IsomerMatchStatus.ruledOut
        : rawPct >= 65
            ? IsomerMatchStatus.supported
            : IsomerMatchStatus.possible;

    return RankedIsomerResult(
      entry: entry,
      scorePercent: hasHardElim ? (rawPct * 0.45).round() : rawPct,
      status: status,
      matchedEvidence: matched,
      eliminatingEvidence: eliminated,
    );
  }

  /// Atom-verified Constitutional & Stereochemical Isomer Atlas (14 benchmark formulas, 54 isomers).
  static const Map<String, List<IsomerEntry>> _isomerAtlas = {
    'C2H6O': [
      IsomerEntry(
        name: 'Ethanol',
        iupac: 'Ethanol',
        formula: 'C2H6O',
        smiles: 'CCO',
        functionalClass: '1° Alcohol',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 2,
        keyIr: [3350, 2970, 1050],
        keyProtonShifts: [1.22, 2.60, 3.70],
        keyCarbonShifts: [18.4, 58.3],
        keyMsFragments: [46, 45, 31],
        diagnosticNote: 'Broad O–H (3350 cm⁻¹); ¹H ethyl triplet (1.22) + quartet (3.70); MS base peak m/z 31 (CH₂=OH⁺).',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: 'Dimethyl Ether',
        iupac: 'Methoxymethane',
        formula: 'C2H6O',
        smiles: 'COC',
        functionalClass: 'Ether',
        isomerType: 'Functional',
        protonSignals: 1,
        carbonCount: 1,
        keyIr: [2950, 1120],
        keyProtonShifts: [3.30],
        keyCarbonShifts: [60.2],
        keyMsFragments: [46, 45, 29],
        diagnosticNote: 'No O–H band; single symmetric ¹H singlet (6H, 3.30 ppm) and 1 unique ¹³C peak.',
      ),
    ],
    'C3H8O': [
      IsomerEntry(
        name: '1-Propanol',
        iupac: 'Propan-1-ol',
        formula: 'C3H8O',
        smiles: 'CCCO',
        functionalClass: '1° Alcohol',
        isomerType: 'Positional',
        protonSignals: 4,
        carbonCount: 3,
        keyIr: [3340, 2960, 1055],
        keyProtonShifts: [0.93, 1.58, 2.40, 3.58],
        keyCarbonShifts: [10.0, 25.8, 64.4],
        keyMsFragments: [60, 59, 31],
        diagnosticNote: '3 unique ¹³C peaks; MS α-cleavage base peak at m/z 31 (CH₂=OH⁺).',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: '2-Propanol (Isopropanol)',
        iupac: 'Propan-2-ol',
        formula: 'C3H8O',
        smiles: 'CC(O)C',
        functionalClass: '2° Alcohol',
        isomerType: 'Positional',
        protonSignals: 3,
        carbonCount: 2,
        keyIr: [3340, 2970, 1130],
        keyProtonShifts: [1.20, 2.20, 4.02],
        keyCarbonShifts: [25.1, 64.5],
        keyMsFragments: [60, 45, 43],
        diagnosticNote: 'Only 2 unique ¹³C peaks (symmetry!); ¹H isopropyl doublet (6H, 1.20) + septet (1H, 4.02); MS base m/z 45.',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: 'Ethyl Methyl Ether',
        iupac: 'Methoxyethane',
        formula: 'C3H8O',
        smiles: 'CCOC',
        functionalClass: 'Ether',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [2970, 1120],
        keyProtonShifts: [1.20, 3.32, 3.44],
        keyCarbonShifts: [15.1, 58.0, 68.1],
        keyMsFragments: [60, 45, 31],
        diagnosticNote: 'No O–H band in IR; 3H OCH₃ singlet at 3.32 ppm + ethyl triplet/quartet.',
      ),
    ],
    'C3H6O': [
      IsomerEntry(
        name: 'Acetone',
        iupac: 'Propan-2-one',
        formula: 'C3H6O',
        smiles: 'CC(=O)C',
        functionalClass: 'Ketone',
        isomerType: 'Functional',
        protonSignals: 1,
        carbonCount: 2,
        keyIr: [1715, 1365],
        keyProtonShifts: [2.17],
        keyCarbonShifts: [30.9, 206.7],
        keyMsFragments: [58, 43],
        diagnosticNote: 'Ultra-symmetric: 1 ¹H singlet (6H, 2.17 ppm), 2 ¹³C signals (206.7 ppm C=O), MS base m/z 43 (CH₃CO⁺).',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: 'Propanal',
        iupac: 'Propanal',
        formula: 'C3H6O',
        smiles: 'CCC=O',
        functionalClass: 'Aldehyde',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [2725, 2820, 1730],
        keyProtonShifts: [1.10, 2.46, 9.79],
        keyCarbonShifts: [5.9, 37.2, 202.7],
        keyMsFragments: [58, 57, 29],
        diagnosticNote: 'Aldehyde ¹H at 9.79 ppm + IR Fermi doublet (2725/2820 cm⁻¹); 3 unique ¹³C peaks.',
        hasCarbonyl: true,
        isAldehyde: true,
      ),
      IsomerEntry(
        name: 'Allyl Alcohol',
        iupac: 'Prop-2-en-1-ol',
        formula: 'C3H6O',
        smiles: 'C=CCO',
        functionalClass: 'Unsaturated Alcohol',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 3,
        keyIr: [3340, 1645, 1030],
        keyProtonShifts: [2.60, 4.12, 5.15, 5.98],
        keyCarbonShifts: [63.5, 115.2, 137.4],
        keyMsFragments: [58, 57, 31],
        diagnosticNote: 'No C=O; broad O–H (3340 cm⁻¹) + C=C (1645 cm⁻¹) + vinyl ¹H (5.1–6.0 ppm).',
        hasOhOrNh: true,
        isAlkene: true,
      ),
      IsomerEntry(
        name: 'Propylene Oxide',
        iupac: '2-Methyloxirane',
        formula: 'C3H6O',
        smiles: 'CC1CO1',
        functionalClass: 'Epoxide (Cyclic Ether)',
        isomerType: 'Ring-Chain',
        protonSignals: 4,
        carbonCount: 3,
        keyIr: [2990, 1265, 830],
        keyProtonShifts: [1.32, 2.43, 2.75, 2.98],
        keyCarbonShifts: [17.8, 47.9, 48.0],
        keyMsFragments: [58, 43, 28],
        diagnosticNote: 'No C=O or O–H; strained epoxide ring protons at 2.4–3.0 ppm (diastereotopic CH₂).',
        stereochemistryNote: 'Chiral center at C2 → (R) & (S) enantiomers',
      ),
    ],
    'C3H6O2': [
      IsomerEntry(
        name: 'Propanoic Acid',
        iupac: 'Propanoic acid',
        formula: 'C3H6O2',
        smiles: 'CCC(=O)O',
        functionalClass: 'Carboxylic Acid',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [3050, 1712, 1240],
        keyProtonShifts: [1.16, 2.38, 11.75],
        keyCarbonShifts: [8.8, 27.5, 180.7],
        keyMsFragments: [74, 57, 45],
        diagnosticNote: 'Very broad acid O–H (2500–3300 cm⁻¹) + ¹H –COOH singlet at ~11.75 ppm.',
        hasOhOrNh: true,
        hasCarbonyl: true,
        isCarboxylicAcid: true,
      ),
      IsomerEntry(
        name: 'Methyl Acetate',
        iupac: 'Methyl ethanoate',
        formula: 'C3H6O2',
        smiles: 'CC(=O)OC',
        functionalClass: 'Ester',
        isomerType: 'Functional',
        protonSignals: 2,
        carbonCount: 3,
        keyIr: [1745, 1245, 1050],
        keyProtonShifts: [2.05, 3.67],
        keyCarbonShifts: [20.6, 51.5, 171.3],
        keyMsFragments: [74, 59, 43],
        diagnosticNote: 'Two clean 3H singlets in ¹H NMR (2.05 acetyl + 3.67 OCH₃); ester C=O at 1745 cm⁻¹.',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: 'Ethyl Formate',
        iupac: 'Ethyl methanoate',
        formula: 'C3H6O2',
        smiles: 'CCOC=O',
        functionalClass: 'Formate Ester',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [1730, 1185],
        keyProtonShifts: [1.30, 4.22, 8.06],
        keyCarbonShifts: [14.1, 60.0, 161.2],
        keyMsFragments: [74, 45, 31],
        diagnosticNote: 'Diagnostic formate H–C(=O)O singlet at δ 8.06 ppm + ethyl triplet/quartet.',
        hasCarbonyl: true,
      ),
    ],
    'C3H7Br': [
      IsomerEntry(
        name: '1-Bromopropane',
        iupac: '1-Bromopropane',
        formula: 'C3H7Br',
        smiles: 'CCCBr',
        functionalClass: '1° Alkyl Bromide',
        isomerType: 'Positional',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [2965, 645],
        keyProtonShifts: [1.03, 1.88, 3.40],
        keyCarbonShifts: [13.0, 26.1, 35.6],
        keyMsFragments: [122, 124, 43],
        diagnosticNote: '3 unique ¹³C peaks; ¹H shows CH₂–Br triplet (2H, 3.40 ppm); MS 1:1 Br doublet at 122/124.',
      ),
      IsomerEntry(
        name: '2-Bromopropane',
        iupac: '2-Bromopropane',
        formula: 'C3H7Br',
        smiles: 'CC(Br)C',
        functionalClass: '2° Alkyl Bromide',
        isomerType: 'Positional',
        protonSignals: 2,
        carbonCount: 2,
        keyIr: [2970, 615],
        keyProtonShifts: [1.71, 4.28],
        keyCarbonShifts: [28.4, 45.2],
        keyMsFragments: [122, 124, 43],
        diagnosticNote: 'Only 2 unique ¹³C peaks (symmetry!); ¹H shows isopropyl 6H doublet (1.71) + 1H septet (4.28).',
      ),
    ],
    'C4H10O': [
      IsomerEntry(
        name: '1-Butanol',
        iupac: 'Butan-1-ol',
        formula: 'C4H10O',
        smiles: 'CCCCO',
        functionalClass: '1° Alcohol',
        isomerType: 'Positional / Chain',
        protonSignals: 5,
        carbonCount: 4,
        keyIr: [3340, 2960, 1070],
        keyProtonShifts: [0.93, 1.38, 1.56, 2.20, 3.63],
        keyCarbonShifts: [13.9, 19.1, 34.8, 62.6],
        keyMsFragments: [74, 56, 31],
        diagnosticNote: '4 unique ¹³C peaks; CH₂–OH triplet at 3.63 ppm; MS base peak m/z 56 (M−H₂O) & m/z 31.',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: '2-Butanol',
        iupac: 'Butan-2-ol',
        formula: 'C4H10O',
        smiles: 'CCC(O)C',
        functionalClass: '2° Alcohol',
        isomerType: 'Positional',
        protonSignals: 5,
        carbonCount: 4,
        keyIr: [3350, 2970, 1110],
        keyProtonShifts: [0.94, 1.19, 1.48, 2.00, 3.73],
        keyCarbonShifts: [9.9, 22.6, 32.0, 69.2],
        keyMsFragments: [74, 59, 45],
        diagnosticNote: '4 unique ¹³C peaks; MS base peak m/z 45 (CH₃CH=OH⁺, loss of ethyl radical).',
        stereochemistryNote: 'Chiral center at C2 → (R) & (S) enantiomers',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: 'Isobutanol',
        iupac: '2-Methylpropan-1-ol',
        formula: 'C4H10O',
        smiles: 'CC(C)CO',
        functionalClass: '1° Alcohol',
        isomerType: 'Chain',
        protonSignals: 4,
        carbonCount: 3,
        keyIr: [3340, 2960, 1045],
        keyProtonShifts: [0.91, 1.76, 2.15, 3.39],
        keyCarbonShifts: [19.0, 30.9, 69.8],
        keyMsFragments: [74, 43, 31],
        diagnosticNote: 'Only 3 unique ¹³C peaks; ¹H CH₂–OH is a 2H doublet at 3.39 ppm.',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: 'tert-Butanol',
        iupac: '2-Methylpropan-2-ol',
        formula: 'C4H10O',
        smiles: 'CC(C)(C)O',
        functionalClass: '3° Alcohol',
        isomerType: 'Chain / Positional',
        protonSignals: 2,
        carbonCount: 2,
        keyIr: [3360, 2975, 1200],
        keyProtonShifts: [1.26, 2.05],
        keyCarbonShifts: [31.2, 69.1],
        keyMsFragments: [74, 59, 41],
        diagnosticNote: 'Highest symmetry alcohol: 2 ¹³C peaks, 1 sharp 9H singlet at 1.26 ppm, MS base peak m/z 59.',
        hasOhOrNh: true,
      ),
      IsomerEntry(
        name: 'Diethyl Ether',
        iupac: 'Ethoxyethane',
        formula: 'C4H10O',
        smiles: 'CCOCC',
        functionalClass: 'Ether',
        isomerType: 'Functional / Metamer',
        protonSignals: 2,
        carbonCount: 2,
        keyIr: [2975, 1120],
        keyProtonShifts: [1.21, 3.48],
        keyCarbonShifts: [15.3, 65.9],
        keyMsFragments: [74, 59, 31],
        diagnosticNote: 'No O–H band; symmetric 2 ¹³C peaks and classic ethyl triplet (6H, 1.21) + quartet (4H, 3.48).',
      ),
      IsomerEntry(
        name: 'Methyl Propyl Ether',
        iupac: '1-Methoxypropane',
        formula: 'C4H10O',
        smiles: 'CCCOC',
        functionalClass: 'Ether',
        isomerType: 'Metamer',
        protonSignals: 4,
        carbonCount: 4,
        keyIr: [2960, 1125],
        keyProtonShifts: [0.92, 1.59, 3.33, 3.35],
        keyCarbonShifts: [10.6, 22.9, 58.5, 74.6],
        keyMsFragments: [74, 45],
        diagnosticNote: 'No O–H band; 4 unique ¹³C peaks + 3H OCH₃ singlet at 3.33 ppm; MS base peak m/z 45.',
      ),
    ],
    'C4H8O': [
      IsomerEntry(
        name: '2-Butanone (MEK)',
        iupac: 'Butan-2-one',
        formula: 'C4H8O',
        smiles: 'CCC(=O)C',
        functionalClass: 'Ketone',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 4,
        keyIr: [1718, 1365],
        keyProtonShifts: [1.06, 2.14, 2.45],
        keyCarbonShifts: [7.9, 29.4, 36.9, 209.3],
        keyMsFragments: [72, 57, 43],
        diagnosticNote: 'Ketone C=O (1718 cm⁻¹, 209.3 ppm); 3H singlet (2.14) + ethyl triplet/quartet; MS base m/z 43.',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: 'Butanal',
        iupac: 'Butanal',
        formula: 'C4H8O',
        smiles: 'CCCC=O',
        functionalClass: 'Aldehyde',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 4,
        keyIr: [2720, 2820, 1728],
        keyProtonShifts: [0.96, 1.66, 2.42, 9.77],
        keyCarbonShifts: [13.7, 15.6, 45.8, 202.7],
        keyMsFragments: [72, 44, 43],
        diagnosticNote: 'Aldehyde ¹H triplet at 9.77 ppm + IR 2720/2820 cm⁻¹; McLafferty rearrangement peak at m/z 44.',
        hasCarbonyl: true,
        isAldehyde: true,
      ),
      IsomerEntry(
        name: 'Isobutanal',
        iupac: '2-Methylpropanal',
        formula: 'C4H8O',
        smiles: 'CC(C)C=O',
        functionalClass: 'Aldehyde',
        isomerType: 'Chain',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [2715, 2820, 1730],
        keyProtonShifts: [1.11, 2.41, 9.65],
        keyCarbonShifts: [15.5, 41.1, 204.8],
        keyMsFragments: [72, 43, 41],
        diagnosticNote: 'Only 3 unique ¹³C peaks; aldehyde ¹H doublet at 9.65 ppm + isopropyl 6H doublet (1.11).',
        hasCarbonyl: true,
        isAldehyde: true,
      ),
      IsomerEntry(
        name: 'Tetrahydrofuran (THF)',
        iupac: 'Oxolane',
        formula: 'C4H8O',
        smiles: 'C1CCOC1',
        functionalClass: 'Cyclic Ether',
        isomerType: 'Ring-Chain',
        protonSignals: 2,
        carbonCount: 2,
        keyIr: [2975, 1070],
        keyProtonShifts: [1.85, 3.75],
        keyCarbonShifts: [25.6, 67.9],
        keyMsFragments: [72, 71, 42],
        diagnosticNote: 'No C=O or O–H; symmetric 2 ¹³C peaks (25.6, 67.9 ppm) and 2 equal 4H ¹H multiplets.',
      ),
    ],
    'C4H8O2': [
      IsomerEntry(
        name: 'Ethyl Acetate',
        iupac: 'Ethyl ethanoate',
        formula: 'C4H8O2',
        smiles: 'CCOC(=O)C',
        functionalClass: 'Ester',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 4,
        keyIr: [1740, 1240, 1050],
        keyProtonShifts: [1.26, 2.04, 4.12],
        keyCarbonShifts: [14.2, 21.0, 60.4, 171.2],
        keyMsFragments: [88, 70, 43],
        diagnosticNote: 'Ester C=O (1740 cm⁻¹); O–CH₂ quartet at 4.12 ppm + acetyl 3H singlet at 2.04 ppm; MS base m/z 43.',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: 'Methyl Propanoate',
        iupac: 'Methyl propanoate',
        formula: 'C4H8O2',
        smiles: 'CCC(=O)OC',
        functionalClass: 'Ester',
        isomerType: 'Metamer',
        protonSignals: 3,
        carbonCount: 4,
        keyIr: [1742, 1195],
        keyProtonShifts: [1.14, 2.34, 3.67],
        keyCarbonShifts: [9.1, 27.5, 51.5, 174.9],
        keyMsFragments: [88, 59, 57],
        diagnosticNote: 'Distinguished from ethyl acetate by O–CH₃ 3H singlet at 3.67 ppm and MS base peak m/z 57 (EtCO⁺).',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: 'Butanoic Acid',
        iupac: 'Butanoic acid',
        formula: 'C4H8O2',
        smiles: 'CCCC(=O)O',
        functionalClass: 'Carboxylic Acid',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 4,
        keyIr: [3050, 1712, 1280],
        keyProtonShifts: [0.97, 1.67, 2.34, 11.70],
        keyCarbonShifts: [13.6, 18.2, 36.0, 180.1],
        keyMsFragments: [88, 73, 60],
        diagnosticNote: 'Broad acid O–H + ¹H ~11.7 ppm; classic McLafferty MS base peak at m/z 60.',
        hasOhOrNh: true,
        hasCarbonyl: true,
        isCarboxylicAcid: true,
      ),
      IsomerEntry(
        name: 'Isobutyric Acid',
        iupac: '2-Methylpropanoic acid',
        formula: 'C4H8O2',
        smiles: 'CC(C)C(=O)O',
        functionalClass: 'Carboxylic Acid',
        isomerType: 'Chain',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [3050, 1710, 1245],
        keyProtonShifts: [1.20, 2.58, 11.80],
        keyCarbonShifts: [18.8, 34.0, 183.7],
        keyMsFragments: [88, 73, 43],
        diagnosticNote: 'Only 3 unique ¹³C peaks; isopropyl 6H doublet (1.20) + 1H septet (2.58) + –COOH (11.8).',
        hasOhOrNh: true,
        hasCarbonyl: true,
        isCarboxylicAcid: true,
      ),
      IsomerEntry(
        name: '1,4-Dioxane',
        iupac: '1,4-Dioxane',
        formula: 'C4H8O2',
        smiles: 'C1COCCO1',
        functionalClass: 'Cyclic Diether',
        isomerType: 'Ring-Chain',
        protonSignals: 1,
        carbonCount: 1,
        keyIr: [2960, 1120],
        keyProtonShifts: [3.70],
        keyCarbonShifts: [67.1],
        keyMsFragments: [88, 58, 28],
        diagnosticNote: 'No C=O or O–H; single ultra-symmetric ¹H singlet (8H, 3.70 ppm) and 1 unique ¹³C peak (67.1 ppm).',
      ),
    ],
    'C4H9Br': [
      IsomerEntry(
        name: '1-Bromobutane',
        iupac: '1-Bromobutane',
        formula: 'C4H9Br',
        smiles: 'CCCCBr',
        functionalClass: '1° Alkyl Bromide',
        isomerType: 'Positional',
        protonSignals: 4,
        carbonCount: 4,
        keyIr: [2960, 645],
        keyProtonShifts: [0.94, 1.46, 1.85, 3.41],
        keyCarbonShifts: [13.4, 21.6, 33.6, 34.9],
        keyMsFragments: [136, 138, 57],
        diagnosticNote: '4 unique ¹³C peaks; CH₂–Br triplet at 3.41 ppm; MS 1:1 Br doublet at 136/138.',
      ),
      IsomerEntry(
        name: '2-Bromobutane',
        iupac: '2-Bromobutane',
        formula: 'C4H9Br',
        smiles: 'CCC(Br)C',
        functionalClass: '2° Alkyl Bromide',
        isomerType: 'Positional',
        protonSignals: 4,
        carbonCount: 4,
        keyIr: [2970, 615],
        keyProtonShifts: [1.03, 1.70, 1.83, 4.08],
        keyCarbonShifts: [12.0, 26.2, 34.1, 53.7],
        keyMsFragments: [136, 138, 57],
        diagnosticNote: '4 unique ¹³C peaks; CH–Br sextet at 4.08 ppm.',
        stereochemistryNote: 'Chiral center at C2 → (R) & (S) enantiomers',
      ),
      IsomerEntry(
        name: '1-Bromo-2-methylpropane',
        iupac: '1-Bromo-2-methylpropane',
        formula: 'C4H9Br',
        smiles: 'CC(C)CBr',
        functionalClass: '1° Alkyl Bromide',
        isomerType: 'Chain',
        protonSignals: 3,
        carbonCount: 3,
        keyIr: [2965, 650],
        keyProtonShifts: [1.02, 1.94, 3.29],
        keyCarbonShifts: [21.1, 30.4, 42.1],
        keyMsFragments: [136, 138, 57],
        diagnosticNote: '3 unique ¹³C peaks; CH₂–Br is a 2H doublet at 3.29 ppm.',
      ),
      IsomerEntry(
        name: 'tert-Butyl Bromide',
        iupac: '2-Bromo-2-methylpropane',
        formula: 'C4H9Br',
        smiles: 'CC(C)(C)Br',
        functionalClass: '3° Alkyl Bromide',
        isomerType: 'Chain / Positional',
        protonSignals: 1,
        carbonCount: 2,
        keyIr: [2975, 515],
        keyProtonShifts: [1.76],
        keyCarbonShifts: [36.5, 61.5],
        keyMsFragments: [136, 138, 57],
        diagnosticNote: 'Only 1 sharp 9H ¹H singlet (1.76 ppm) and 2 ¹³C peaks; MS base peak m/z 57 (t-Bu⁺).',
      ),
    ],
    'C5H10O': [
      IsomerEntry(
        name: '3-Pentanone',
        iupac: 'Pentan-3-one',
        formula: 'C5H10O',
        smiles: 'CCC(=O)CC',
        functionalClass: 'Symmetric Ketone',
        isomerType: 'Positional',
        protonSignals: 2,
        carbonCount: 3,
        keyIr: [1716, 1460],
        keyProtonShifts: [1.06, 2.43],
        keyCarbonShifts: [7.8, 35.5, 211.8],
        keyMsFragments: [86, 57, 29],
        diagnosticNote: 'Symmetric! Only 2 ¹H signals (6H triplet + 4H quartet), 3 ¹³C peaks, MS base m/z 57 (EtCO⁺).',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: '2-Pentanone',
        iupac: 'Pentan-2-one',
        formula: 'C5H10O',
        smiles: 'CCCC(=O)C',
        functionalClass: 'Methyl Ketone',
        isomerType: 'Positional',
        protonSignals: 4,
        carbonCount: 5,
        keyIr: [1718, 1365],
        keyProtonShifts: [0.92, 1.60, 2.13, 2.41],
        keyCarbonShifts: [13.7, 17.3, 29.8, 45.7, 209.1],
        keyMsFragments: [86, 71, 58, 43],
        diagnosticNote: '5 unique ¹³C peaks; 3H methyl ketone singlet (2.13 ppm); McLafferty MS peak m/z 58 + base m/z 43.',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: '3-Methyl-2-butanone',
        iupac: '3-Methylbutan-2-one',
        formula: 'C5H10O',
        smiles: 'CC(C)C(=O)C',
        functionalClass: 'Branched Ketone',
        isomerType: 'Chain',
        protonSignals: 3,
        carbonCount: 4,
        keyIr: [1718, 1360],
        keyProtonShifts: [1.10, 2.14, 2.58],
        keyCarbonShifts: [18.2, 27.6, 41.6, 212.5],
        keyMsFragments: [86, 43],
        diagnosticNote: '4 unique ¹³C peaks; 3H singlet (2.14) + isopropyl 6H doublet (1.10) & 1H septet (2.58).',
        hasCarbonyl: true,
      ),
      IsomerEntry(
        name: 'Pentanal',
        iupac: 'Pentanal',
        formula: 'C5H10O',
        smiles: 'CCCCC=O',
        functionalClass: 'Aldehyde',
        isomerType: 'Functional',
        protonSignals: 5,
        carbonCount: 5,
        keyIr: [2720, 2820, 1728],
        keyProtonShifts: [0.92, 1.35, 1.62, 2.42, 9.77],
        keyCarbonShifts: [13.8, 22.3, 24.3, 43.7, 202.9],
        keyMsFragments: [86, 58, 44],
        diagnosticNote: 'Aldehyde ¹H at 9.77 ppm + IR 2720/2820 cm⁻¹; McLafferty MS base peak m/z 44.',
        hasCarbonyl: true,
        isAldehyde: true,
      ),
      IsomerEntry(
        name: 'Cyclopentanol',
        iupac: 'Cyclopentanol',
        formula: 'C5H10O',
        smiles: 'OC1CCCC1',
        functionalClass: 'Cycloalkanol',
        isomerType: 'Ring-Chain',
        protonSignals: 4,
        carbonCount: 3,
        keyIr: [3340, 2955, 1065],
        keyProtonShifts: [1.55, 1.76, 2.20, 4.30],
        keyCarbonShifts: [23.3, 35.5, 73.9],
        keyMsFragments: [86, 57],
        diagnosticNote: 'No C=O; broad O–H (3340 cm⁻¹), only 3 unique ¹³C signals due to mirror symmetry.',
        hasOhOrNh: true,
      ),
    ],
    'C7H8O': [
      IsomerEntry(
        name: 'Benzyl Alcohol',
        iupac: 'Phenylmethanol',
        formula: 'C7H8O',
        smiles: 'OCc1ccccc1',
        functionalClass: 'Benzylic Alcohol',
        isomerType: 'Functional / Positional',
        protonSignals: 3,
        carbonCount: 5,
        keyIr: [3330, 3030, 1495, 1020],
        keyProtonShifts: [2.40, 4.65, 7.33],
        keyCarbonShifts: [65.1, 127.0, 127.6, 128.5, 140.9],
        keyMsFragments: [108, 107, 91, 79],
        diagnosticNote: 'Broad O–H; benzylic CH₂ singlet (2H, 4.65 ppm); 5 unique ¹³C signals (65.1 ppm C–O).',
        hasOhOrNh: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'Anisole',
        iupac: 'Methoxybenzene',
        formula: 'C7H8O',
        smiles: 'COc1ccccc1',
        functionalClass: 'Aryl Ether',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 5,
        keyIr: [3040, 1600, 1245, 1040],
        keyProtonShifts: [3.79, 6.91, 6.95, 7.28],
        keyCarbonShifts: [55.2, 114.0, 120.7, 129.5, 159.7],
        keyMsFragments: [108, 93, 78, 65],
        diagnosticNote: 'No O–H band! Diagnostic Ar–OCH₃ 3H singlet at 3.79 ppm + ¹³C at 55.2 & 159.7 ppm.',
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'p-Cresol',
        iupac: '4-Methylphenol',
        formula: 'C7H8O',
        smiles: 'Cc1ccc(O)cc1',
        functionalClass: 'Phenol (para)',
        isomerType: 'Positional',
        protonSignals: 4,
        carbonCount: 5,
        keyIr: [3350, 1615, 1515, 815],
        keyProtonShifts: [2.27, 4.85, 6.72, 7.02],
        keyCarbonShifts: [20.5, 115.2, 130.1, 130.2, 153.2],
        keyMsFragments: [108, 107, 77],
        diagnosticNote: 'Symmetric para AA′BB′ pair of 2H doublets (6.72, 7.02 ppm) + 5 unique ¹³C peaks + IR 815 cm⁻¹.',
        hasOhOrNh: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'o-Cresol',
        iupac: '2-Methylphenol',
        formula: 'C7H8O',
        smiles: 'Cc1ccccc1O',
        functionalClass: 'Phenol (ortho)',
        isomerType: 'Positional',
        protonSignals: 6,
        carbonCount: 7,
        keyIr: [3400, 1595, 750],
        keyProtonShifts: [2.25, 4.70, 6.76, 6.84, 7.09, 7.12],
        keyCarbonShifts: [15.8, 115.0, 120.8, 123.9, 127.1, 131.1, 153.8],
        keyMsFragments: [108, 107, 90, 77],
        diagnosticNote: '7 unique ¹³C signals (unsymmetric ortho ring) + IR ortho out-of-plane band at 750 cm⁻¹.',
        hasOhOrNh: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'm-Cresol',
        iupac: '3-Methylphenol',
        formula: 'C7H8O',
        smiles: 'Cc1cccc(O)c1',
        functionalClass: 'Phenol (meta)',
        isomerType: 'Positional',
        protonSignals: 6,
        carbonCount: 7,
        keyIr: [3340, 1595, 775, 690],
        keyProtonShifts: [2.30, 4.85, 6.64, 6.66, 6.75, 7.12],
        keyCarbonShifts: [21.3, 112.4, 116.1, 121.6, 129.4, 139.8, 155.5],
        keyMsFragments: [108, 107, 79],
        diagnosticNote: '7 unique ¹³C signals; meta ring IR bands at 775 & 690 cm⁻¹.',
        hasOhOrNh: true,
        isAromatic: true,
      ),
    ],
    'C8H10': [
      IsomerEntry(
        name: 'p-Xylene',
        iupac: '1,4-Dimethylbenzene',
        formula: 'C8H10',
        smiles: 'Cc1ccc(C)cc1',
        functionalClass: 'Para-Disubstituted Arene',
        isomerType: 'Positional',
        protonSignals: 2,
        carbonCount: 3,
        keyIr: [3020, 1515, 795],
        keyProtonShifts: [2.31, 7.06],
        keyCarbonShifts: [21.0, 129.0, 134.7],
        keyMsFragments: [106, 91],
        diagnosticNote: 'Textbook symmetry: ONLY 3 unique ¹³C peaks and 2 ¹H singlets (6H at 2.31, 4H at 7.06)!',
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'o-Xylene',
        iupac: '1,2-Dimethylbenzene',
        formula: 'C8H10',
        smiles: 'Cc1ccccc1C',
        functionalClass: 'Ortho-Disubstituted Arene',
        isomerType: 'Positional',
        protonSignals: 3,
        carbonCount: 4,
        keyIr: [3020, 1495, 742],
        keyProtonShifts: [2.27, 7.10, 7.14],
        keyCarbonShifts: [19.8, 125.9, 129.7, 136.6],
        keyMsFragments: [106, 91],
        diagnosticNote: '4 unique ¹³C peaks (C₂v mirror plane) + ortho IR band at 742 cm⁻¹.',
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'm-Xylene',
        iupac: '1,3-Dimethylbenzene',
        formula: 'C8H10',
        smiles: 'Cc1cccc(C)c1',
        functionalClass: 'Meta-Disubstituted Arene',
        isomerType: 'Positional',
        protonSignals: 4,
        carbonCount: 5,
        keyIr: [3020, 1610, 768, 690],
        keyProtonShifts: [2.32, 6.98, 7.00, 7.16],
        keyCarbonShifts: [21.4, 126.2, 128.3, 130.0, 137.9],
        keyMsFragments: [106, 91],
        diagnosticNote: '5 unique ¹³C peaks (mirror plane through C2 & C5) + meta IR bands (768, 690 cm⁻¹).',
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'Ethylbenzene',
        iupac: 'Ethylbenzene',
        formula: 'C8H10',
        smiles: 'CCc1ccccc1',
        functionalClass: 'Monosubstituted Arene',
        isomerType: 'Positional / Chain',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [3030, 1495, 745, 698],
        keyProtonShifts: [1.24, 2.65, 7.18, 7.28],
        keyCarbonShifts: [15.7, 29.0, 125.7, 127.9, 128.4, 144.3],
        keyMsFragments: [106, 91],
        diagnosticNote: '6 unique ¹³C peaks + classic ethyl triplet (3H, 1.24) & quartet (2H, 2.65); MS base m/z 91.',
        isAromatic: true,
      ),
    ],
    'C8H8O': [
      IsomerEntry(
        name: 'Acetophenone',
        iupac: '1-Phenylethan-1-one',
        formula: 'C8H8O',
        smiles: 'CC(=O)c1ccccc1',
        functionalClass: 'Aryl Ketone',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [3050, 1685, 1600, 1450],
        keyProtonShifts: [2.60, 7.46, 7.56, 7.96],
        keyCarbonShifts: [26.6, 128.3, 128.6, 133.1, 137.1, 198.1],
        keyMsFragments: [120, 105, 77],
        diagnosticNote: 'Conjugated aryl ketone C=O (1685 cm⁻¹, 198.1 ppm); 3H singlet (2.60); MS base peak m/z 105 (PhCO⁺).',
        hasCarbonyl: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'Phenylacetaldehyde',
        iupac: '2-Phenylethanal',
        formula: 'C8H8O',
        smiles: 'O=CCc1ccccc1',
        functionalClass: 'Benzylic Aldehyde',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 6,
        keyIr: [2725, 2825, 1725, 1495],
        keyProtonShifts: [3.68, 7.30, 9.74],
        keyCarbonShifts: [50.6, 127.4, 129.0, 129.6, 131.9, 199.4],
        keyMsFragments: [120, 91, 92],
        diagnosticNote: 'Unconjugated aldehyde C=O (1725 cm⁻¹) + ¹H –CHO triplet at 9.74 ppm + benzylic CH₂ (3.68); MS base m/z 91.',
        hasCarbonyl: true,
        isAldehyde: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'p-Tolualdehyde',
        iupac: '4-Methylbenzaldehyde',
        formula: 'C8H8O',
        smiles: 'Cc1ccc(C=O)cc1',
        functionalClass: 'Aromatic Aldehyde (para)',
        isomerType: 'Functional / Positional',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [2735, 2825, 1700, 1608, 815],
        keyProtonShifts: [2.43, 7.32, 7.77, 9.96],
        keyCarbonShifts: [21.8, 129.7, 129.8, 134.2, 145.5, 192.0],
        keyMsFragments: [120, 119, 91],
        diagnosticNote: 'Conjugated aryl –CHO singlet at 9.96 ppm + para AA′BB′ doublets (7.32, 7.77) + Ar–CH₃ (2.43).',
        hasCarbonyl: true,
        isAldehyde: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'Styrene Oxide',
        iupac: '2-Phenyloxirane',
        formula: 'C8H8O',
        smiles: 'c1ccc(C2CO2)cc1',
        functionalClass: 'Aryl Epoxide',
        isomerType: 'Ring-Chain',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [3040, 1255, 875],
        keyProtonShifts: [2.80, 3.15, 3.86, 7.33],
        keyCarbonShifts: [51.2, 52.4, 125.5, 128.2, 128.5, 137.7],
        keyMsFragments: [120, 91, 90],
        diagnosticNote: 'No C=O! Three diagnostic epoxide C–H multiplets (2.80, 3.15, 3.86 ppm).',
        stereochemistryNote: 'Chiral center at benzylic C2 → (R) & (S) enantiomers',
        isAromatic: true,
      ),
    ],
    'C8H8O2': [
      IsomerEntry(
        name: 'Methyl Benzoate',
        iupac: 'Methyl benzoate',
        formula: 'C8H8O2',
        smiles: 'COC(=O)c1ccccc1',
        functionalClass: 'Aryl Ester',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [1725, 1280, 1110],
        keyProtonShifts: [3.92, 7.44, 7.56, 8.04],
        keyCarbonShifts: [52.1, 128.4, 129.6, 130.2, 132.9, 167.1],
        keyMsFragments: [136, 105, 77],
        diagnosticNote: 'Conjugated ester C=O (1725 cm⁻¹); OCH₃ 3H singlet (3.92 ppm); ortho Ar–H at 8.04; MS base m/z 105.',
        hasCarbonyl: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'Phenyl Acetate',
        iupac: 'Phenyl ethanoate',
        formula: 'C8H8O2',
        smiles: 'CC(=O)Oc1ccccc1',
        functionalClass: 'Phenolic Ester',
        isomerType: 'Functional / Metamer',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [1765, 1210],
        keyProtonShifts: [2.29, 7.09, 7.22, 7.38],
        keyCarbonShifts: [21.1, 121.6, 125.8, 129.4, 150.7, 169.5],
        keyMsFragments: [136, 94, 43],
        diagnosticNote: 'High-frequency phenolic ester C=O (1765 cm⁻¹); acetyl 3H singlet (2.29); MS base peak m/z 94 (phenol).',
        hasCarbonyl: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'Phenylacetic Acid',
        iupac: '2-Phenylacetic acid',
        formula: 'C8H8O2',
        smiles: 'O=C(O)Cc1ccccc1',
        functionalClass: 'Carboxylic Acid',
        isomerType: 'Functional',
        protonSignals: 3,
        carbonCount: 6,
        keyIr: [3030, 1705, 1235],
        keyProtonShifts: [3.65, 7.30, 11.40],
        keyCarbonShifts: [41.1, 127.4, 128.7, 129.4, 133.4, 178.1],
        keyMsFragments: [136, 91],
        diagnosticNote: 'Broad acid O–H + ¹H ~11.4 ppm + benzylic CH₂ singlet (2H, 3.65); MS base m/z 91.',
        hasOhOrNh: true,
        hasCarbonyl: true,
        isCarboxylicAcid: true,
        isAromatic: true,
      ),
      IsomerEntry(
        name: 'p-Anisaldehyde',
        iupac: '4-Methoxybenzaldehyde',
        formula: 'C8H8O2',
        smiles: 'COc1ccc(C=O)cc1',
        functionalClass: 'Aromatic Aldehyde-Ether',
        isomerType: 'Functional',
        protonSignals: 4,
        carbonCount: 6,
        keyIr: [2740, 2840, 1685, 1600, 1260],
        keyProtonShifts: [3.88, 7.00, 7.83, 9.88],
        keyCarbonShifts: [55.6, 114.3, 129.9, 132.0, 164.6, 190.8],
        keyMsFragments: [136, 135, 107, 77],
        diagnosticNote: 'Aldehyde ¹H singlet (9.88 ppm) + Ar–OCH₃ singlet (3.88 ppm) + para AA′BB′ doublets.',
        hasCarbonyl: true,
        isAldehyde: true,
        isAromatic: true,
      ),
    ],
  };

  /// Exposes all curated formulas for testing and discovery.
  static List<String> get supportedFormulas => _isomerAtlas.keys.toList(growable: false);
}
