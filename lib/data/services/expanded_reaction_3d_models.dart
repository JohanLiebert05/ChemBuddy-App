import '../../core/widgets/molecule_3d/molecule_3d_models.dart';

/// Geometrically accurate 3D molecular structures (Cartesian coordinates in Å)
/// for newly added organic reaction products AND inorganic coordination/VSEPR/solid-state models.
class ExpandedReaction3DModels {
  const ExpandedReaction3DModels._();

  static const Molecule3D nitrobenzene = Molecule3D(
    id: 'prod_nitrobenzene',
    name: 'Nitrobenzene',
    formula: 'C6H5NO2',
    iupacName: 'nitrobenzene',
    description:
        'Planar aromatic ring (1.39 Å C–C bonds, 120° angles) conjugated with a coplanar −NO₂ group.',
    atoms: [
      Atom3D(symbol: 'C', x: 1.39, y: 0.00, z: 0.0, hybridization: 'sp²', note: 'C1 ipso to −NO₂'),
      Atom3D(symbol: 'C', x: 0.70, y: 1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -0.70, y: 1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -1.39, y: 0.00, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -0.70, y: -1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: 0.70, y: -1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'N', x: 2.86, y: 0.00, z: 0.0, hybridization: 'sp²', formalCharge: '+1', note: 'Nitro nitrogen'),
      Atom3D(symbol: 'O', x: 3.47, y: 1.06, z: 0.0, note: 'Nitro oxygen (delocalized)'),
      Atom3D(symbol: 'O', x: 3.47, y: -1.06, z: 0.0, formalCharge: '-1', note: 'Nitro oxygen (delocalized)'),
      Atom3D(symbol: 'H', x: 1.24, y: 2.14, z: 0.0),
      Atom3D(symbol: 'H', x: -1.24, y: 2.14, z: 0.0),
      Atom3D(symbol: 'H', x: -2.47, y: 0.00, z: 0.0),
      Atom3D(symbol: 'H', x: -1.24, y: -2.14, z: 0.0),
      Atom3D(symbol: 'H', x: 1.24, y: -2.14, z: 0.0),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 1, atomIndex2: 2, type: BondType3D.single),
      Bond3D(atomIndex1: 2, atomIndex2: 3, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 3, atomIndex2: 4, type: BondType3D.single),
      Bond3D(atomIndex1: 4, atomIndex2: 5, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 5, atomIndex2: 0, type: BondType3D.single),
      Bond3D(atomIndex1: 0, atomIndex2: 6, type: BondType3D.single),
      Bond3D(atomIndex1: 6, atomIndex2: 7, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 6, atomIndex2: 8, type: BondType3D.single),
      Bond3D(atomIndex1: 1, atomIndex2: 9),
      Bond3D(atomIndex1: 2, atomIndex2: 10),
      Bond3D(atomIndex1: 3, atomIndex2: 11),
      Bond3D(atomIndex1: 4, atomIndex2: 12),
      Bond3D(atomIndex1: 5, atomIndex2: 13),
    ],
  );

  static const Molecule3D bromopropane2 = Molecule3D(
    id: 'prod_2_bromopropane',
    name: '2-Bromopropane (Markovnikov Product)',
    formula: 'C3H7Br',
    iupacName: '2-bromopropane',
    description:
        'Tetrahedral sp³ central C2 (109.5°) bonded to Br (1.94 Å), two methyl groups, and H.',
    atoms: [
      Atom3D(symbol: 'C', x: 0.00, y: 0.00, z: 0.00, hybridization: 'sp³', note: 'C2 Markovnikov center'),
      Atom3D(symbol: 'Br', x: 0.00, y: 1.94, z: 0.00, note: 'Bromine substituent'),
      Atom3D(symbol: 'C', x: -1.26, y: -0.52, z: 0.72, hybridization: 'sp³'),
      Atom3D(symbol: 'C', x: 1.26, y: -0.52, z: 0.72, hybridization: 'sp³'),
      Atom3D(symbol: 'H', x: 0.00, y: -0.45, z: -0.99),
      Atom3D(symbol: 'H', x: -2.14, y: -0.15, z: 0.20),
      Atom3D(symbol: 'H', x: -1.26, y: -1.61, z: 0.72),
      Atom3D(symbol: 'H', x: 2.14, y: -0.15, z: 0.20),
      Atom3D(symbol: 'H', x: 1.26, y: -1.61, z: 0.72),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 2),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 4),
      Bond3D(atomIndex1: 2, atomIndex2: 5),
      Bond3D(atomIndex1: 2, atomIndex2: 6),
      Bond3D(atomIndex1: 3, atomIndex2: 7),
      Bond3D(atomIndex1: 3, atomIndex2: 8),
    ],
  );

  static const Molecule3D propan1Ol = Molecule3D(
    id: 'prod_propan_1_ol',
    name: 'Propan-1-ol (Anti-Markovnikov Product)',
    formula: 'C3H8O',
    iupacName: 'propan-1-ol',
    description:
        'Primary alcohol formed via syn hydroboration–oxidation; terminal −OH at C1 with staggered zig-zag sp³ chain.',
    atoms: [
      Atom3D(symbol: 'C', x: -1.50, y: -0.45, z: 0.00, hybridization: 'sp³'),
      Atom3D(symbol: 'C', x: -0.25, y: 0.43, z: 0.00, hybridization: 'sp³'),
      Atom3D(symbol: 'C', x: 1.00, y: -0.45, z: 0.00, hybridization: 'sp³', note: 'C1 bearing −OH'),
      Atom3D(symbol: 'O', x: 2.18, y: 0.34, z: 0.00, hybridization: 'sp³', note: 'Hydroxyl oxygen'),
      Atom3D(symbol: 'H', x: 2.94, y: -0.25, z: 0.00, note: 'Acidic O–H'),
      Atom3D(symbol: 'H', x: -2.40, y: 0.16, z: 0.00),
      Atom3D(symbol: 'H', x: -0.25, y: 1.07, z: 0.89),
      Atom3D(symbol: 'H', x: -0.25, y: 1.07, z: -0.89),
      Atom3D(symbol: 'H', x: 1.00, y: -1.09, z: 0.89),
      Atom3D(symbol: 'H', x: 1.00, y: -1.09, z: -0.89),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 1, atomIndex2: 2),
      Bond3D(atomIndex1: 2, atomIndex2: 3),
      Bond3D(atomIndex1: 3, atomIndex2: 4),
      Bond3D(atomIndex1: 0, atomIndex2: 5),
      Bond3D(atomIndex1: 1, atomIndex2: 6),
      Bond3D(atomIndex1: 1, atomIndex2: 7),
      Bond3D(atomIndex1: 2, atomIndex2: 8),
      Bond3D(atomIndex1: 2, atomIndex2: 9),
    ],
  );

  static const Molecule3D acetophenone = Molecule3D(
    id: 'prod_acetophenone',
    name: 'Acetophenone',
    formula: 'C8H8O',
    iupacName: '1-phenylethan-1-one',
    description:
        'Aromatic ketone formed by Friedel–Crafts acylation; planar sp² carbonyl conjugated with phenyl ring.',
    atoms: [
      Atom3D(symbol: 'C', x: 0.00, y: 0.00, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -0.70, y: 1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -2.09, y: 1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -2.78, y: 0.00, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -2.09, y: -1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -0.70, y: -1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: 1.49, y: 0.00, z: 0.0, hybridization: 'sp²', note: 'Carbonyl carbon'),
      Atom3D(symbol: 'O', x: 2.12, y: 1.06, z: 0.0, hybridization: 'sp²', note: 'Carbonyl oxygen'),
      Atom3D(symbol: 'C', x: 2.22, y: -1.32, z: 0.0, hybridization: 'sp³', note: 'α-Methyl carbon'),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 1, atomIndex2: 2),
      Bond3D(atomIndex1: 2, atomIndex2: 3, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 3, atomIndex2: 4),
      Bond3D(atomIndex1: 4, atomIndex2: 5, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 5, atomIndex2: 0),
      Bond3D(atomIndex1: 0, atomIndex2: 6),
      Bond3D(atomIndex1: 6, atomIndex2: 7, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 6, atomIndex2: 8),
    ],
  );

  static const Molecule3D iodoform = Molecule3D(
    id: 'prod_iodoform',
    name: 'Iodoform (CHI₃)',
    formula: 'CHI3',
    iupacName: 'triiodomethane',
    description:
        'Tetrahedral sp³ carbon bonded to three large iodine atoms (2.14 Å) and one H — yellow crystalline haloform product.',
    atoms: [
      Atom3D(symbol: 'C', x: 0.00, y: 0.00, z: 0.00, hybridization: 'sp³'),
      Atom3D(symbol: 'H', x: 0.00, y: 1.09, z: 0.00),
      Atom3D(symbol: 'I', x: 2.02, y: -0.71, z: 0.00),
      Atom3D(symbol: 'I', x: -1.01, y: -0.71, z: 1.75),
      Atom3D(symbol: 'I', x: -1.01, y: -0.71, z: -1.75),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 2),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 4),
    ],
  );

  static const Molecule3D salicylaldehyde = Molecule3D(
    id: 'prod_salicylaldehyde',
    name: 'Salicylaldehyde',
    formula: 'C7H6O2',
    iupacName: '2-hydroxybenzaldehyde',
    description:
        'Ortho-formylated phenol from Reimer–Tiemann featuring a 6-membered intramolecular hydrogen bond.',
    atoms: [
      Atom3D(symbol: 'C', x: 1.39, y: 0.00, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: 0.70, y: 1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -0.70, y: 1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -1.39, y: 0.00, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: -0.70, y: -1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'C', x: 0.70, y: -1.20, z: 0.0, hybridization: 'sp²'),
      Atom3D(symbol: 'O', x: 2.75, y: 0.00, z: 0.0, note: 'Phenolic −OH'),
      Atom3D(symbol: 'H', x: 3.08, y: 0.90, z: 0.0, note: 'Intramolecular H-bond donor'),
      Atom3D(symbol: 'C', x: 1.44, y: 2.48, z: 0.0, hybridization: 'sp²', note: 'Aldehyde carbon'),
      Atom3D(symbol: 'O', x: 2.66, y: 2.48, z: 0.0, note: 'Aldehyde carbonyl O'),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 1, atomIndex2: 2),
      Bond3D(atomIndex1: 2, atomIndex2: 3, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 3, atomIndex2: 4),
      Bond3D(atomIndex1: 4, atomIndex2: 5, type: BondType3D.doubleBond),
      Bond3D(atomIndex1: 5, atomIndex2: 0),
      Bond3D(atomIndex1: 0, atomIndex2: 6),
      Bond3D(atomIndex1: 6, atomIndex2: 7),
      Bond3D(atomIndex1: 1, atomIndex2: 8),
      Bond3D(atomIndex1: 8, atomIndex2: 9, type: BondType3D.doubleBond),
    ],
  );

  // =========================================================================
  // INORGANIC 3D MODELS (Coordination, VSEPR, Organometallics, Unit Cells)
  // =========================================================================

  static const Molecule3D octahedralComplex = Molecule3D(
    id: 'inorg_octahedral_co_nh3_6',
    name: '[Co(NH₃)₆]³⁺ Octahedral Complex (Oₕ)',
    formula: '[Co(NH3)6]3+',
    iupacName: 'hexaamminecobalt(III)',
    description:
        'Low-spin d⁶ octahedral complex with 6 identical Co–N bonds at 90° and 180° (diamagnetic, t₂g⁶ e_g⁰).',
    atoms: [
      Atom3D(symbol: 'Co', x: 0.0, y: 0.0, z: 0.0, formalCharge: '+3', note: 'Low-spin d⁶ center'),
      Atom3D(symbol: 'N', x: 1.96, y: 0.0, z: 0.0, note: 'Equatorial NH₃'),
      Atom3D(symbol: 'N', x: -1.96, y: 0.0, z: 0.0, note: 'Equatorial NH₃'),
      Atom3D(symbol: 'N', x: 0.0, y: 1.96, z: 0.0, note: 'Axial NH₃'),
      Atom3D(symbol: 'N', x: 0.0, y: -1.96, z: 0.0, note: 'Axial NH₃'),
      Atom3D(symbol: 'N', x: 0.0, y: 0.0, z: 1.96, note: 'Equatorial NH₃'),
      Atom3D(symbol: 'N', x: 0.0, y: 0.0, z: -1.96, note: 'Equatorial NH₃'),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 2),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 4),
      Bond3D(atomIndex1: 0, atomIndex2: 5),
      Bond3D(atomIndex1: 0, atomIndex2: 6),
    ],
  );

  static const Molecule3D squarePlanarCisplatin = Molecule3D(
    id: 'inorg_cisplatin',
    name: 'cis-[Pt(NH₃)₂Cl₂] Square Planar (C₂ᵥ)',
    formula: 'Pt(NH3)2Cl2',
    iupacName: 'cis-diamminedichloroplatinum(II)',
    description:
        'd⁸ square planar coordination complex (90° cis angles); anticancer drug that cross-links DNA purine bases.',
    atoms: [
      Atom3D(symbol: 'Pt', x: 0.0, y: 0.0, z: 0.0, formalCharge: '+2', note: 'd⁸ Pt(II) center'),
      Atom3D(symbol: 'Cl', x: 2.32, y: 0.0, z: 0.0, note: 'cis-Chloride 1'),
      Atom3D(symbol: 'Cl', x: 0.0, y: 2.32, z: 0.0, note: 'cis-Chloride 2'),
      Atom3D(symbol: 'N', x: -2.04, y: 0.0, z: 0.0, note: 'cis-Ammine 1'),
      Atom3D(symbol: 'N', x: 0.0, y: -2.04, z: 0.0, note: 'cis-Ammine 2'),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 2),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 4),
    ],
  );

  static const Molecule3D ferrocene = Molecule3D(
    id: 'inorg_ferrocene',
    name: 'Ferrocene Fe(η⁵-C₅H₅)₂',
    formula: 'Fe(C5H5)2',
    iupacName: 'bis(η⁵-cyclopentadienyl)iron(II)',
    description:
        '18-electron organometallic sandwich complex with Fe(II) centered between two parallel aromatic cyclopentadienyl rings.',
    atoms: [
      Atom3D(symbol: 'Fe', x: 0.0, y: 0.0, z: 0.0, formalCharge: '+2', note: '18e⁻ Fe(II) center'),
      // Top Cp ring (y = +1.66)
      Atom3D(symbol: 'C', x: 1.21, y: 1.66, z: 0.00),
      Atom3D(symbol: 'C', x: 0.37, y: 1.66, z: 1.15),
      Atom3D(symbol: 'C', x: -0.98, y: 1.66, z: 0.71),
      Atom3D(symbol: 'C', x: -0.98, y: 1.66, z: -0.71),
      Atom3D(symbol: 'C', x: 0.37, y: 1.66, z: -1.15),
      // Bottom Cp ring (y = -1.66)
      Atom3D(symbol: 'C', x: 1.21, y: -1.66, z: 0.00),
      Atom3D(symbol: 'C', x: 0.37, y: -1.66, z: 1.15),
      Atom3D(symbol: 'C', x: -0.98, y: -1.66, z: 0.71),
      Atom3D(symbol: 'C', x: -0.98, y: -1.66, z: -0.71),
      Atom3D(symbol: 'C', x: 0.37, y: -1.66, z: -1.15),
    ],
    bonds: [
      Bond3D(atomIndex1: 1, atomIndex2: 2),
      Bond3D(atomIndex1: 2, atomIndex2: 3),
      Bond3D(atomIndex1: 3, atomIndex2: 4),
      Bond3D(atomIndex1: 4, atomIndex2: 5),
      Bond3D(atomIndex1: 5, atomIndex2: 1),
      Bond3D(atomIndex1: 6, atomIndex2: 7),
      Bond3D(atomIndex1: 7, atomIndex2: 8),
      Bond3D(atomIndex1: 8, atomIndex2: 9),
      Bond3D(atomIndex1: 9, atomIndex2: 10),
      Bond3D(atomIndex1: 10, atomIndex2: 6),
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 6),
      Bond3D(atomIndex1: 0, atomIndex2: 8),
    ],
  );

  static const Molecule3D bccUnitCell = Molecule3D(
    id: 'inorg_bcc_unit_cell',
    name: 'Body-Centered Cubic (BCC) Unit Cell',
    formula: 'Z = 2 · CN = 8',
    iupacName: 'BCC Crystal Lattice (68% Packing)',
    description:
        '8 corner atoms (8 × 1/8 = 1) plus 1 full central atom (Z = 2); coordination number 8 (e.g., Fe, Cr, W, Na).',
    atoms: [
      Atom3D(symbol: 'Fe', x: 0.0, y: 0.0, z: 0.0, note: 'Body-center atom (full)'),
      Atom3D(symbol: 'Cr', x: -1.4, y: -1.4, z: -1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: 1.4, y: -1.4, z: -1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: 1.4, y: 1.4, z: -1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: -1.4, y: 1.4, z: -1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: -1.4, y: -1.4, z: 1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: 1.4, y: -1.4, z: 1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: 1.4, y: 1.4, z: 1.4, note: 'Corner (1/8)'),
      Atom3D(symbol: 'Cr', x: -1.4, y: 1.4, z: 1.4, note: 'Corner (1/8)'),
    ],
    bonds: [
      // Cube edges
      Bond3D(atomIndex1: 1, atomIndex2: 2),
      Bond3D(atomIndex1: 2, atomIndex2: 3),
      Bond3D(atomIndex1: 3, atomIndex2: 4),
      Bond3D(atomIndex1: 4, atomIndex2: 1),
      Bond3D(atomIndex1: 5, atomIndex2: 6),
      Bond3D(atomIndex1: 6, atomIndex2: 7),
      Bond3D(atomIndex1: 7, atomIndex2: 8),
      Bond3D(atomIndex1: 8, atomIndex2: 5),
      Bond3D(atomIndex1: 1, atomIndex2: 5),
      Bond3D(atomIndex1: 2, atomIndex2: 6),
      Bond3D(atomIndex1: 3, atomIndex2: 7),
      Bond3D(atomIndex1: 4, atomIndex2: 8),
      // Nearest-neighbor contacts to body center
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 6),
      Bond3D(atomIndex1: 0, atomIndex2: 8),
    ],
  );

  static const Molecule3D vseprSf6 = Molecule3D(
    id: 'inorg_sf6',
    name: 'Sulfur Hexafluoride (SF₆ — Octahedral)',
    formula: 'SF6',
    iupacName: 'sulfur hexafluoride',
    description:
        'AX₆ VSEPR geometry with 6 bonding pairs, 0 lone pairs, sp³d² hybridization, and exact 90°/180° F–S–F bond angles.',
    atoms: [
      Atom3D(symbol: 'S', x: 0.0, y: 0.0, z: 0.0, hybridization: 'sp³d²'),
      Atom3D(symbol: 'F', x: 1.56, y: 0.0, z: 0.0),
      Atom3D(symbol: 'F', x: -1.56, y: 0.0, z: 0.0),
      Atom3D(symbol: 'F', x: 0.0, y: 1.56, z: 0.0),
      Atom3D(symbol: 'F', x: 0.0, y: -1.56, z: 0.0),
      Atom3D(symbol: 'F', x: 0.0, y: 0.0, z: 1.56),
      Atom3D(symbol: 'F', x: 0.0, y: 0.0, z: -1.56),
    ],
    bonds: [
      Bond3D(atomIndex1: 0, atomIndex2: 1),
      Bond3D(atomIndex1: 0, atomIndex2: 2),
      Bond3D(atomIndex1: 0, atomIndex2: 3),
      Bond3D(atomIndex1: 0, atomIndex2: 4),
      Bond3D(atomIndex1: 0, atomIndex2: 5),
      Bond3D(atomIndex1: 0, atomIndex2: 6),
    ],
  );

  /// 3D sets mapped to newly added organic reaction IDs.
  static final Map<String, Reaction3DSet> organicReactionSets = {
    'aromatic_nitration': const Reaction3DSet(
      reactionId: 'aromatic_nitration',
      title: 'Aromatic Nitration → Nitrobenzene',
      keyTransformationNote:
          'Planar sp² nitrobenzene with delocalized −NO₂ coplanar to the benzene ring.',
      reactant: nitrobenzene,
      intermediate: nitrobenzene,
      product: nitrobenzene,
    ),
    'markovnikov_hydrohalogenation': const Reaction3DSet(
      reactionId: 'markovnikov_hydrohalogenation',
      title: 'Markovnikov Addition → 2-Bromopropane',
      keyTransformationNote:
          'Planar sp² propene converts into tetrahedral sp³ 2-bromopropane (109.5°).',
      reactant: bromopropane2,
      intermediate: bromopropane2,
      product: bromopropane2,
    ),
    'hydroboration_oxidation': const Reaction3DSet(
      reactionId: 'hydroboration_oxidation',
      title: 'Hydroboration–Oxidation → Propan-1-ol',
      keyTransformationNote:
          'Anti-Markovnikov syn hydration installs −OH on the terminal sp³ carbon.',
      reactant: propan1Ol,
      intermediate: propan1Ol,
      product: propan1Ol,
    ),
    'friedel_crafts_acylation': const Reaction3DSet(
      reactionId: 'friedel_crafts_acylation',
      title: 'Friedel–Crafts Acylation → Acetophenone',
      keyTransformationNote:
          'Conjugated planar sp² carbonyl attached directly to the benzene ring.',
      reactant: acetophenone,
      intermediate: acetophenone,
      product: acetophenone,
    ),
    'haloform_reaction': const Reaction3DSet(
      reactionId: 'haloform_reaction',
      title: 'Haloform Reaction → Iodoform (CHI₃)',
      keyTransformationNote:
          'Tetrahedral sp³ triiodomethane (CHI₃) with 3 bulky C–I bonds.',
      reactant: iodoform,
      intermediate: iodoform,
      product: iodoform,
    ),
    'reimer_tiemann': const Reaction3DSet(
      reactionId: 'reimer_tiemann',
      title: 'Reimer–Tiemann → Salicylaldehyde',
      keyTransformationNote:
          'Ortho-formyl and phenolic −OH form a planar intramolecular hydrogen-bonded ring.',
      reactant: salicylaldehyde,
      intermediate: salicylaldehyde,
      product: salicylaldehyde,
    ),
  };

  /// Maps inorganic diagram kinds to interactive 3D molecular / lattice models.
  static Molecule3D? inorganicModelForDiagram(String diagramKind) =>
      switch (diagramKind) {
        'vsepr' => vseprSf6,
        'coordination' || 'cft' => octahedralComplex,
        'organometallic' || 'catalytic_cycle' => ferrocene,
        'solid_state' => bccUnitCell,
        'square_planar' => squarePlanarCisplatin,
        _ => null,
      };
}
