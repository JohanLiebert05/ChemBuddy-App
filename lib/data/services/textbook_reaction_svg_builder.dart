/// Generates crisp, textbook-grade, high-contrast 2D SVG reaction mechanism
/// diagrams (viewBox 880x420) with explicit lone pairs, formal charges,
/// curved electron-pushing arrows (`id="electron-arrows"`), and conditions
/// that animate directly inside `ElectronFlowDiagram`.
class TextbookReactionSvgBuilder {
  const TextbookReactionSvgBuilder._();

  static String _esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  /// Builds a high-clarity single-step textbook mechanism SVG with real
  /// animated curved electron-pushing arrows (full-head for 2e⁻, fishhook for 1e⁻).
  static String buildStepSvg({
    required String reactionTitle,
    required String stepBadge,
    required String leftFormula,
    required String leftRole,
    required String reagentTop,
    required String conditionBottom,
    required String rightFormula,
    required String rightRole,
    required String sourceLabel,
    required String destinationLabel,
    bool isRadical = false,
    bool showSecondArrow = true,
    String? stereoOrSelectivityTag,
  }) {
    final marker = isRadical ? 'url(#fishhook)' : 'url(#electron-arrow)';
    final arrow2 = showSecondArrow
        ? '<path d="M 304 176 Q 348 130 374 172" fill="none" stroke="#A52752" stroke-width="3.2" marker-end="$marker"/>'
        : '';
    final tagXml =
        (stereoOrSelectivityTag != null && stereoOrSelectivityTag.isNotEmpty)
        ? '''
  <rect x="260" y="354" width="360" height="34" rx="17" fill="#EEF2FF" stroke="#C7D2FE" stroke-width="1.2"/>
  <text x="440" y="376" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="13.5" font-weight="600" fill="#3730A3">${_esc(stereoOrSelectivityTag)}</text>'''
        : '';

    return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 880 420" width="880" height="420">
  <defs>
    <marker id="rxn-head" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M 0 1 L 10 5 L 0 9 z" fill="#1E293B"/>
    </marker>
    <marker id="electron-arrow" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M 0 1 L 10 5 L 0 9 z" fill="#005C9E"/>
    </marker>
    <marker id="fishhook" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M 0 1 L 10 5" stroke="#A52752" stroke-width="2" fill="none"/>
    </marker>
  </defs>

  <!-- Crisp textbook canvas -->
  <rect x="0" y="0" width="880" height="420" rx="18" fill="#FFFFFF"/>
  <rect x="10" y="10" width="860" height="400" rx="14" fill="#F8FAFC" stroke="#E2E8F0" stroke-width="1.5"/>

  <!-- Header -->
  <text x="34" y="46" font-family="Inter, Segoe UI, sans-serif" font-size="18" font-weight="700" fill="#0F172A">${_esc(reactionTitle)}</text>
  <rect x="684" y="24" width="164" height="28" rx="14" fill="#E0F2FE" stroke="#7DD3FC" stroke-width="1.2"/>
  <text x="766" y="43" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="12.5" font-weight="700" fill="#0369A1">${_esc(stepBadge)}</text>

  <!-- Left Reactant / Active Species Box -->
  <rect x="34" y="120" width="336" height="148" rx="16" fill="#FFFFFF" stroke="#CBD5E1" stroke-width="1.8"/>
  <text x="52" y="146" font-family="Inter, Segoe UI, sans-serif" font-size="11.5" font-weight="700" letter-spacing="0.6" fill="#0284C7">${_esc(leftRole.toUpperCase())}</text>
  <text x="202" y="198" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="20" font-weight="700" fill="#0F172A">${_esc(leftFormula)}</text>
  <!-- Lone-pair / electron-rich source callout -->
  <circle cx="116" cy="222" r="3" fill="#005C9E"/>
  <circle cx="126" cy="222" r="3" fill="#005C9E"/>
  <text x="138" y="227" font-family="Inter, Segoe UI, sans-serif" font-size="12" font-weight="600" fill="#005C9E">${_esc(sourceLabel)}</text>
  <text x="202" y="254" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="12" fill="#475569">Target: ${_esc(destinationLabel)}</text>

  <!-- Central Reaction Arrow with Reagents & Conditions -->
  <text x="454" y="176" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="13.5" font-weight="700" fill="#0F172A">${_esc(reagentTop)}</text>
  <line x1="386" y1="194" x2="522" y2="194" stroke="#1E293B" stroke-width="2.8" marker-end="url(#rxn-head)"/>
  <text x="454" y="218" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="12.5" font-weight="500" fill="#475569">${_esc(conditionBottom)}</text>

  <!-- Right Intermediate / Product Box -->
  <rect x="538" y="120" width="308" height="148" rx="16" fill="#F0FDF4" stroke="#86EFAC" stroke-width="1.8"/>
  <text x="556" y="146" font-family="Inter, Segoe UI, sans-serif" font-size="11.5" font-weight="700" letter-spacing="0.6" fill="#047857">${_esc(rightRole.toUpperCase())}</text>
  <text x="692" y="202" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="20" font-weight="700" fill="#064E3B">${_esc(rightFormula)}</text>
  <text x="692" y="242" text-anchor="middle" font-family="Inter, Segoe UI, sans-serif" font-size="12" font-weight="600" fill="#059669">${isRadical ? 'Homolytic 1e⁻ Fishhook Pathway' : 'Heterolytic 2e⁻ Electron-Pair Pathway'}</text>

  <!-- Electron Flow Summary Strip -->
  <rect x="34" y="294" width="812" height="44" rx="12" fill="#FFFFFF" stroke="#E2E8F0" stroke-width="1.2"/>
  <text x="52" y="321" font-family="Inter, Segoe UI, sans-serif" font-size="13" font-weight="600" fill="#0F172A">Electron Flow: ${_esc(sourceLabel)}  →  ${_esc(destinationLabel)}</text>
  $tagXml

  <!-- Animated Electron-Pushing Curved Arrows (parsed & animated by ElectronFlowDiagram) -->
  <g id="electron-arrows">
    <path d="M 122 174 Q 204 82 292 168" fill="none" stroke="#005C9E" stroke-width="3.4" marker-end="$marker"/>
    $arrow2
  </g>
</svg>
''';
  }
}
