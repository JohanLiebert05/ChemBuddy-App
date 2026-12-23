import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Clean offline theme-adaptive scientific schematics for Basics of Inorganic Chemistry.
class InorganicStudyDiagram extends StatelessWidget {
  const InorganicStudyDiagram({
    super.key,
    required this.kind,
    this.height = 218,
  });

  final String kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: CustomPaint(
          painter: _InorganicDiagramPainter(kind: kind, colors: colors),
        ),
      ),
    );
  }
}

class _InorganicDiagramPainter extends CustomPainter {
  const _InorganicDiagramPainter({required this.kind, required this.colors});

  final String kind;
  final ColorScheme colors;

  void _label(
    Canvas c,
    String text,
    Offset pos, {
    Color? color,
    double size = 10.5,
    FontWeight weight = FontWeight.w700,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? colors.onSurface,
          fontSize: size,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(c, pos - Offset(tp.width / 2, tp.height / 2));
  }

  void _arrow(Canvas c, Offset from, Offset to, Color color, {double width = 1.8}) {
    final p = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    c.drawLine(from, to, p);
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const head = 6.5;
    final p1 = Offset(
      to.dx - head * math.cos(angle - 0.5),
      to.dy - head * math.sin(angle - 0.5),
    );
    final p2 = Offset(
      to.dx - head * math.cos(angle + 0.5),
      to.dy - head * math.sin(angle + 0.5),
    );
    c.drawLine(to, p1, p);
    c.drawLine(to, p2, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = (size.height - 20) / 2;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = colors.primary;

    switch (kind) {
      case 'orbital':
        canvas.drawLine(Offset(cx - 96, cy), Offset(cx + 96, cy), Paint()..color = colors.outlineVariant..strokeWidth = 1.3);
        canvas.drawLine(Offset(cx, cy - 64), Offset(cx, cy + 64), Paint()..color = colors.outlineVariant..strokeWidth = 1.3);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - 42, cy), width: 68, height: 38), Paint()..color = colors.primary.withValues(alpha: 0.24));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx - 42, cy), width: 68, height: 38), stroke);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + 42, cy), width: 68, height: 38), Paint()..color = colors.tertiary.withValues(alpha: 0.24));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx + 42, cy), width: 68, height: 38), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..color = colors.tertiary);
        _label(canvas, '+', Offset(cx - 42, cy), color: colors.primary, size: 15);
        _label(canvas, '−', Offset(cx + 42, cy), color: colors.tertiary, size: 15);
        _label(canvas, 'Nodal plane · Radial = n−l−1 · Angular = l', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'vsepr':
        final pts = [
          Offset(cx, cy - 54),
          Offset(cx, cy + 54),
          Offset(cx - 60, cy),
          Offset(cx + 48, cy - 16),
          Offset(cx + 36, cy + 24),
        ];
        for (final p in pts) {
          canvas.drawLine(Offset(cx, cy), p, Paint()..color = colors.onSurfaceVariant..strokeWidth = 2.4);
          canvas.drawCircle(p, 9, Paint()..color = colors.secondary);
        }
        canvas.drawCircle(Offset(cx, cy), 14, Paint()..color = colors.primary);
        _label(canvas, 'A', Offset(cx, cy), color: colors.onPrimary, size: 11.5);
        _label(canvas, 'axial (p-rich)', Offset(cx + 76, cy - 46), color: colors.secondary, size: 10);
        _label(canvas, 'eq (s-rich / lp)', Offset(cx - 94, cy + 24), color: colors.primary, size: 10);
        _label(canvas, 'VSEPR & Bent’s Rule Geometry', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'cft':
        final mid = cy + 4;
        canvas.drawLine(Offset(cx - 118, mid), Offset(cx - 66, mid), Paint()..color = colors.outline..strokeWidth = 2.8);
        _label(canvas, 'free ion', Offset(cx - 92, mid + 16), color: colors.onSurfaceVariant, size: 9.5);
        canvas.drawLine(Offset(cx + 16, mid - 44), Offset(cx + 50, mid - 44), Paint()..color = colors.tertiary..strokeWidth = 3.2);
        canvas.drawLine(Offset(cx + 62, mid - 44), Offset(cx + 96, mid - 44), Paint()..color = colors.tertiary..strokeWidth = 3.2);
        _label(canvas, 'e_g  (+0.6 Δ_o)', Offset(cx + 56, mid - 60), color: colors.tertiary, size: 10.2);
        for (final dx in [4.0, 38.0, 72.0]) {
          canvas.drawLine(Offset(cx + dx, mid + 32), Offset(cx + dx + 26, mid + 32), Paint()..color = colors.primary..strokeWidth = 3.2);
        }
        _label(canvas, 't₂g  (−0.4 Δ_o)', Offset(cx + 52, mid + 48), color: colors.primary, size: 10.2);
        canvas.drawLine(Offset(cx - 66, mid), Offset(cx + 16, mid - 44), Paint()..color = colors.outlineVariant..strokeWidth = 1.3);
        canvas.drawLine(Offset(cx - 66, mid), Offset(cx + 4, mid + 32), Paint()..color = colors.outlineVariant..strokeWidth = 1.3);
        _label(canvas, 'Δ_o', Offset(cx - 16, mid - 4), color: colors.onSurface, size: 11.5);
        _label(canvas, 'Octahedral Crystal Field Splitting', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'redox':
        final origin = Offset(46, size.height - 38);
        canvas.drawLine(origin, Offset(size.width - 30, origin.dy), Paint()..color = colors.outline..strokeWidth = 1.6);
        canvas.drawLine(origin, Offset(origin.dx, 20), Paint()..color = colors.outline..strokeWidth = 1.6);
        final pts = [
          Offset(origin.dx + (size.width - 96) * 0.10, cy - 26),
          Offset(origin.dx + (size.width - 96) * 0.38, cy + 36),
          Offset(origin.dx + (size.width - 96) * 0.66, cy - 18),
          Offset(origin.dx + (size.width - 96) * 0.92, cy - 48),
        ];
        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (var i = 1; i < pts.length; i++) {
          path.lineTo(pts[i].dx, pts[i].dy);
        }
        canvas.drawPath(path, stroke);
        for (final p in pts) {
          canvas.drawCircle(p, 5.2, Paint()..color = colors.primary);
        }
        _label(canvas, 'Valley = stable', Offset(pts[1].dx, pts[1].dy + 16), color: colors.primary, size: 9.8);
        _label(canvas, 'Peak = disproportionates', Offset(pts[2].dx, pts[2].dy - 16), color: colors.tertiary, size: 9.6);
        _label(canvas, 'Frost Diagram (nE° vs Oxidation State)', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'coordination':
        final top = Offset(cx, cy - 54);
        final bot = Offset(cx, cy + 54);
        final l = Offset(cx - 72, cy);
        final r = Offset(cx + 72, cy);
        final sq = Path()..moveTo(cx - 72, cy)..lineTo(cx, cy - 20)..lineTo(cx + 72, cy)..lineTo(cx, cy + 20)..close();
        canvas.drawPath(sq, Paint()..color = colors.primary.withValues(alpha: 0.14));
        canvas.drawPath(sq, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..color = colors.primary);
        for (final p in [top, bot, l, r]) {
          canvas.drawLine(Offset(cx, cy), p, Paint()..color = colors.onSurfaceVariant..strokeWidth = 2.4);
          canvas.drawCircle(p, 8.5, Paint()..color = colors.secondary);
        }
        canvas.drawCircle(Offset(cx, cy), 14, Paint()..color = colors.primary);
        _label(canvas, 'M', Offset(cx, cy), color: colors.onPrimary, size: 11.5);
        _label(canvas, 'Octahedral Coordination (CN = 6)', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'organometallic':
        final mPos = Offset(cx - 68, cy);
        final cPos = Offset(cx + 12, cy);
        final oPos = Offset(cx + 78, cy);
        canvas.drawLine(mPos, cPos, Paint()..color = colors.primary..strokeWidth = 3.2);
        canvas.drawLine(cPos.translate(0, -5), oPos.translate(0, -5), Paint()..color = colors.secondary..strokeWidth = 2.4);
        canvas.drawLine(cPos, oPos, Paint()..color = colors.secondary..strokeWidth = 2.4);
        canvas.drawLine(cPos.translate(0, 5), oPos.translate(0, 5), Paint()..color = colors.secondary..strokeWidth = 2.4);
        canvas.drawCircle(mPos, 17, Paint()..color = colors.primary);
        canvas.drawCircle(cPos, 14, Paint()..color = colors.surfaceContainerHighest);
        canvas.drawCircle(oPos, 14, Paint()..color = colors.tertiaryContainer);
        _label(canvas, 'M', mPos, color: colors.onPrimary, size: 11.5);
        _label(canvas, 'C', cPos, size: 11.5);
        _label(canvas, 'O', oPos, color: colors.onTertiaryContainer, size: 11.5);
        _label(canvas, 'σ-donation →', Offset(cx - 26, cy - 34), color: colors.secondary, size: 10.4);
        _label(canvas, '← dπ → π* backbonding', Offset(cx - 26, cy + 34), color: colors.primary, size: 10.4);
        _label(canvas, 'Synergic M–CO Bonding (↓ν_CO)', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'cluster_bio':
        final pts = [
          Offset(cx, cy - 54),
          Offset(cx - 56, cy - 4),
          Offset(cx + 56, cy - 4),
          Offset(cx, cy + 50),
          Offset(cx - 22, cy + 12),
        ];
        for (var i = 0; i < pts.length; i++) {
          for (var j = i + 1; j < pts.length; j++) {
            canvas.drawLine(pts[i], pts[j], Paint()..color = colors.primary.withValues(alpha: 0.45)..strokeWidth = 1.8);
          }
          canvas.drawCircle(pts[i], 7.5, Paint()..color = colors.primary);
        }
        _label(canvas, 'closo (n+1) · nido (n+2) · arachno (n+3)', Offset(cx, size.height - 15), color: colors.onSurfaceVariant, size: 10.2);

      case 'mo_diagram':
        // Molecular Orbital energy-level diagram for O2 (paramagnetic, BO = 2.0)
        final leftX = cx - 96;
        final rightX = cx + 96;
        final lvlPaint = Paint()..color = colors.primary..strokeWidth = 2.6;
        final antiPaint = Paint()..color = colors.tertiary..strokeWidth = 2.6;
        final aoPaint = Paint()..color = colors.outline..strokeWidth = 2.2;
        final dash = Paint()..color = colors.outlineVariant.withValues(alpha: 0.7)..strokeWidth = 1.1;

        // Energy axis
        _arrow(canvas, Offset(24, size.height - 34), Offset(24, 18), colors.onSurfaceVariant, width: 1.5);
        _label(canvas, 'E', const Offset(14, 24), color: colors.onSurfaceVariant, size: 10);

        // Atomic 2p levels
        final aoY = cy - 6;
        canvas.drawLine(Offset(leftX - 24, aoY), Offset(leftX + 16, aoY), aoPaint);
        canvas.drawLine(Offset(rightX - 16, aoY), Offset(rightX + 24, aoY), aoPaint);
        _label(canvas, '2p', Offset(leftX - 4, aoY - 12), color: colors.onSurfaceVariant, size: 9.8);
        _label(canvas, '2p', Offset(rightX + 4, aoY - 12), color: colors.onSurfaceVariant, size: 9.8);

        // MO levels: sigma*2p (top), pi*2p (2 unpaired spins!), pi2p, sigma2p
        final ySigStar = cy - 62;
        final yPiStar = cy - 34;
        final yPi = cy + 20;
        final ySig = cy + 48;

        // Connecting tie lines
        canvas.drawLine(Offset(leftX + 16, aoY), Offset(cx - 18, ySigStar), dash);
        canvas.drawLine(Offset(rightX - 16, aoY), Offset(cx + 18, ySigStar), dash);
        canvas.drawLine(Offset(leftX + 16, aoY), Offset(cx - 18, ySig), dash);
        canvas.drawLine(Offset(rightX - 16, aoY), Offset(cx + 18, ySig), dash);

        canvas.drawLine(Offset(cx - 18, ySigStar), Offset(cx + 18, ySigStar), antiPaint);
        _label(canvas, 'σ*₂p', Offset(cx + 38, ySigStar), color: colors.tertiary, size: 9.6);

        // pi*2p degenerate pair with 2 parallel up-spins
        canvas.drawLine(Offset(cx - 34, yPiStar), Offset(cx - 6, yPiStar), antiPaint);
        canvas.drawLine(Offset(cx + 6, yPiStar), Offset(cx + 34, yPiStar), antiPaint);
        _label(canvas, '↑', Offset(cx - 20, yPiStar - 10), color: colors.tertiary, size: 12);
        _label(canvas, '↑', Offset(cx + 20, yPiStar - 10), color: colors.tertiary, size: 12);
        _label(canvas, 'π*₂p (2 unpaired)', Offset(cx + 80, yPiStar), color: colors.tertiary, size: 9.2);

        // pi2p filled pair
        canvas.drawLine(Offset(cx - 34, yPi), Offset(cx - 6, yPi), lvlPaint);
        canvas.drawLine(Offset(cx + 6, yPi), Offset(cx + 34, yPi), lvlPaint);
        _label(canvas, '↑↓', Offset(cx - 20, yPi - 10), color: colors.primary, size: 11);
        _label(canvas, '↑↓', Offset(cx + 20, yPi - 10), color: colors.primary, size: 11);
        _label(canvas, 'π₂p', Offset(cx + 52, yPi), color: colors.primary, size: 9.6);

        // sigma2p filled
        canvas.drawLine(Offset(cx - 18, ySig), Offset(cx + 18, ySig), lvlPaint);
        _label(canvas, '↑↓', Offset(cx, ySig - 10), color: colors.primary, size: 11);
        _label(canvas, 'σ₂p', Offset(cx + 38, ySig), color: colors.primary, size: 9.6);

        _label(canvas, 'MO Diagram (O₂ · Paramagnetic · Bond Order = 2.0)', Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 10);

      case 'solid_state':
        // 3D-projected BCC Unit Cell + Schottky/Frenkel inset
        final leftCx = cx - 64;
        final s = 44.0;
        final dx = 22.0;
        final dy = -16.0;
        final front = [
          Offset(leftCx - s, cy + s - 8),
          Offset(leftCx + s, cy + s - 8),
          Offset(leftCx + s, cy - s + 8),
          Offset(leftCx - s, cy - s + 8),
        ];
        final back = front.map((p) => p.translate(dx, dy)).toList();
        final edge = Paint()..color = colors.outline..strokeWidth = 1.6;
        final backEdge = Paint()..color = colors.outlineVariant..strokeWidth = 1.2;
        for (var i = 0; i < 4; i++) {
          final next = (i + 1) % 4;
          canvas.drawLine(back[i], back[next], backEdge);
          canvas.drawLine(front[i], back[i], backEdge);
          canvas.drawLine(front[i], front[next], edge);
        }
        for (final p in [...back, ...front]) {
          canvas.drawCircle(p, 5.5, Paint()..color = colors.secondary);
        }
        // Body-centered atom
        final center = Offset(leftCx + dx / 2, cy + dy / 2);
        canvas.drawCircle(center, 9.5, Paint()..color = colors.primary);
        _label(canvas, 'BCC (Z=2)', Offset(leftCx + 10, cy + s + 12), color: colors.primary, size: 9.6);

        // Right-side Ionic Lattice & Vacancy (Schottky / F-center)
        final rx = cx + 76;
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            final pt = Offset(rx - 36 + c * 36, cy - 36 + r * 36);
            if (r == 1 && c == 1) {
              canvas.drawCircle(
                pt,
                9,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 2
                  ..color = colors.tertiary,
              );
              _label(canvas, 'e⁻', pt, color: colors.tertiary, size: 9.5);
            } else {
              final isCat = (r + c).isEven;
              canvas.drawCircle(
                pt,
                isCat ? 6.5 : 8.5,
                Paint()..color = isCat ? colors.primary : colors.secondary.withValues(alpha: 0.75),
              );
              _label(canvas, isCat ? '+' : '−', pt, color: colors.onPrimary, size: 9);
            }
          }
        }
        _label(canvas, 'Vacancy / F-Center', Offset(rx, cy + s + 12), color: colors.tertiary, size: 9.6);
        _label(canvas, 'Unit Cells (SC/BCC/FCC) & Crystal Point Defects', Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 10);

      case 'ellingham':
        // Ellingham ΔG° vs T thermodynamic reduction diagram
        final ox = 46.0;
        final oy = size.height - 36;
        final topY = 20.0;
        final endX = size.width - 28;
        canvas.drawLine(Offset(ox, oy), Offset(endX, oy), Paint()..color = colors.outline..strokeWidth = 1.6);
        canvas.drawLine(Offset(ox, oy), Offset(ox, topY), Paint()..color = colors.outline..strokeWidth = 1.6);
        _label(canvas, 'ΔG°', Offset(24, topY + 12), color: colors.onSurfaceVariant, size: 9.8);
        _label(canvas, 'T (K) →', Offset(endX - 24, oy - 10), color: colors.onSurfaceVariant, size: 9.5);

        // Metal oxide lines sloping UPWARD (ΔS° < 0)
        canvas.drawLine(Offset(ox + 12, oy - 34), Offset(endX - 18, topY + 76), Paint()..color = colors.secondary..strokeWidth = 2.4);
        _label(canvas, 'Al → Al₂O₃', Offset(ox + 64, oy - 22), color: colors.secondary, size: 9.4);

        canvas.drawLine(Offset(ox + 12, oy - 96), Offset(endX - 18, topY + 26), Paint()..color = colors.primary..strokeWidth = 2.5);
        _label(canvas, 'Fe → FeO', Offset(ox + 62, oy - 106), color: colors.primary, size: 9.4);

        // 2C + O2 -> 2CO sloping DOWNWARD (ΔS° > 0)
        final cStart = Offset(ox + 14, topY + 26);
        final cEnd = Offset(endX - 18, oy - 54);
        canvas.drawLine(cStart, cEnd, Paint()..color = colors.tertiary..strokeWidth = 2.8);
        _label(canvas, '2C + O₂ → 2CO (ΔS° > 0)', Offset(endX - 96, oy - 68), color: colors.tertiary, size: 9.4);

        // Crossing point marker
        final cross = Offset((ox + endX) / 2 - 12, cy - 16);
        canvas.drawCircle(cross, 5, Paint()..color = colors.tertiary);
        _label(canvas, 'T_red', cross.translate(0, -14), color: colors.onSurface, size: 9.2);
        _label(canvas, 'Ellingham Diagram: Lower Line Reduces Upper Oxide', Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 10);

      case 'main_group':
        // Diagonal Relationships (Li->Mg, Be->Al, B->Si) + Fajan's Polarization
        final leftBase = cx - 96;
        final row1 = ['Li', 'Be', 'B'];
        final row2 = ['Na', 'Mg', 'Al', 'Si'];
        for (var i = 0; i < row1.length; i++) {
          final p1 = Offset(leftBase + i * 42, cy - 30);
          final p2 = Offset(leftBase + (i + 1) * 42, cy + 26);
          canvas.drawCircle(p1, 13, Paint()..color = colors.primaryContainer);
          _label(canvas, row1[i], p1, color: colors.onPrimaryContainer, size: 10.5);
          _arrow(canvas, p1.translate(10, 10), p2.translate(-10, -10), colors.primary, width: 1.8);
        }
        for (var i = 0; i < row2.length; i++) {
          final p = Offset(leftBase + i * 42, cy + 26);
          canvas.drawCircle(p, 13, Paint()..color = colors.secondaryContainer);
          _label(canvas, row2[i], p, color: colors.onSecondaryContainer, size: 10.5);
        }
        // Fajan's polarization motif on the right
        final fx = cx + 82;
        canvas.drawCircle(Offset(fx - 34, cy - 2), 11, Paint()..color = colors.primary);
        _label(canvas, 'M⁺', Offset(fx - 34, cy - 2), color: colors.onPrimary, size: 9.8);
        canvas.drawOval(Rect.fromCenter(center: Offset(fx + 14, cy - 2), width: 58, height: 34), Paint()..color = colors.tertiary.withValues(alpha: 0.25));
        canvas.drawOval(Rect.fromCenter(center: Offset(fx + 14, cy - 2), width: 58, height: 34), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = colors.tertiary);
        _label(canvas, 'X⁻ polarized', Offset(fx + 14, cy - 2), color: colors.tertiary, size: 9.2);
        _label(canvas, 'Fajan’s Rules', Offset(fx - 4, cy + 32), color: colors.onSurfaceVariant, size: 9.6);
        _label(canvas, 'Diagonal Relationships & Ionic Polarization', Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 10);

      case 'qualitative_analysis':
        // Cation Groups I–V precipitation cascade
        final groups = [
          ('Grp I', 'dil. HCl', 'AgCl↓', colors.primary),
          ('Grp II', 'H₂S / H⁺', 'CuS↓', colors.secondary),
          ('Grp III', 'NH₄OH', 'Fe(OH)₃↓', colors.tertiary),
          ('Grp IV', 'H₂S / OH⁻', 'ZnS↓', colors.primary),
          ('Grp V', 'CO₃²⁻', 'BaCO₃↓', colors.secondary),
        ];
        final margin = 16.0;
        final gap = 6.0;
        final boxW = (size.width - margin * 2 - gap * (groups.length - 1)) / groups.length;
        for (var i = 0; i < groups.length; i++) {
          final (g, reag, ppt, col) = groups[i];
          final left = margin + i * (boxW + gap);
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(left, cy - 42, boxW, 84),
            const Radius.circular(12),
          );
          canvas.drawRRect(rect, Paint()..color = col.withValues(alpha: 0.14));
          canvas.drawRRect(rect, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = col);
          final midX = left + boxW / 2;
          _label(canvas, g, Offset(midX, cy - 24), color: col, size: 10.2);
          _label(canvas, reag, Offset(midX, cy), color: colors.onSurface, size: 8.8);
          _label(canvas, ppt, Offset(midX, cy + 24), color: colors.onSurfaceVariant, size: 8.8);
        }
        _label(canvas, 'Systematic Qualitative Cation Separation (K_sp & Common-Ion Control)', Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 9.6);

      case 'catalytic_cycle':
        // Organometallic 3-step catalytic cycle ring
        final r = 52.0;
        canvas.drawCircle(
          Offset(cx, cy),
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = colors.primary.withValues(alpha: 0.5),
        );
        final nodes = [
          (Offset(cx, cy - r), '1. Oxidative\nAddition', colors.primary),
          (Offset(cx + r * 0.92, cy + r * 0.55), '2. Migratory\nInsertion', colors.secondary),
          (Offset(cx - r * 0.92, cy + r * 0.55), '3. Reductive\nElimination', colors.tertiary),
        ];
        for (final (pos, text, col) in nodes) {
          canvas.drawCircle(pos, 10, Paint()..color = col);
          _label(canvas, text, pos.translate(0, pos.dy < cy ? -22 : 24), color: col, size: 9.4);
        }
        _label(canvas, '16e⁻ / 18e⁻\nCycle', Offset(cx, cy), color: colors.onSurface, size: 10);
        _label(canvas, 'Organometallic Catalytic Cycle', Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 10);

      default:
        final baseY = size.height - 38;
        canvas.drawLine(Offset(32, baseY), Offset(size.width - 32, baseY), Paint()..color = colors.outline..strokeWidth = 1.6);
        final peaks = [
          (0.22, 68.0, colors.primary),
          (0.42, 104.0, colors.secondary),
          (0.62, 56.0, colors.tertiary),
          (0.79, 86.0, colors.primary),
        ];
        for (final (fx, h, col) in peaks) {
          final x = size.width * fx;
          canvas.drawLine(Offset(x, baseY), Offset(x, baseY - h), Paint()..color = col..strokeWidth = 4.5..strokeCap = StrokeCap.round);
        }
        final caption = switch (kind) {
          'acid_base' => 'HSAB · Hard–Hard / Soft–Soft & EDTA Chelation',
          'solid_symmetry' => 'Bravais Lattice · Symmetry · Band Gap & Magnetism',
          'spectra' => 'Electronic Transitions (d–d, f–f, LMCT, MLCT)',
          'mechanism' => 'D / I_d / I_a / A · S_N1CB · Marcus ET',
          _ => 'IR · Raman · Multinuclear NMR · EPR · Mössbauer',
        };
        _label(canvas, caption, Offset(cx, size.height - 14), color: colors.onSurfaceVariant, size: 10);
    }
  }

  @override
  bool shouldRepaint(covariant _InorganicDiagramPainter old) =>
      old.kind != kind || old.colors != colors;
}
