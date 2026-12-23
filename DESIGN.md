# ChemBuddy Design System (v4.2 — Liquid Glass + Classic)

ChemBuddy has two persisted appearance modes, selectable as preview cards in Profile: Liquid Glass layers translucent, softly highlighted surfaces over a low-contrast ambient canvas; Classic keeps the opaque Material surface treatment. Both modes use the same accessible typography, responsive layouts, and feature behavior. The selected mode and light/dark palette are applied through the root theme and shared components so screens stay visually consistent. Appearance is stored locally for fast startup and remains available across sign-out; no appearance-specific Supabase preference schema currently exists.

The Profile color collection includes curated palettes, a separate fan collection of sports and equipment-inspired palettes, and prism gradients. Fan palettes use original color combinations and generic Material icons rather than team or brand artwork.

---

## Color & Tonal Surface System

ChemBuddy uses Material 3 `DynamicSchemeVariant.tonalSpot` roles for both Dark and Light modes. Classic keeps the opaque tonal ladder below. Liquid Glass uses the same contrast-aware colors with a translucent surface ladder; `soft` and `crystal` finishes vary opacity and selective blur, while `solid` remains opaque. `GlassTokens` and `LiquidGlassContainer` centralize these choices. High-contrast mode forces opaque surfaces, and blur is reserved for floating/transient surfaces rather than repeated list cards.

### Dark Tonal Surface Ladder
| Role | Base Tone | Purpose |
|:---|:---|:---|
| `surfaceContainerLowest` | `#0B0C0E` | Deepest recessed wells and tracks |
| `surface` | `#101114` (+2.5% seed tint) | App scaffold canvas with soft top atmospheric wash |
| `surfaceContainerLow` | `#16181D` (+3.5% seed tint) | Primary cards, grouped containers, assistant messages |
| `surfaceContainer` | `#1B1D23` (+4.5% seed tint) | Floating dock, pill search bars, segmented controls, inner wells |
| `surfaceContainerHigh` | `#22252C` (+5.5% seed tint) | Interactive secondary controls and chips |
| `surfaceContainerHighest` | `#2B2E37` (+7.0% seed tint) | Progress tracks and elevated pill badges |

### Light Tonal Surface Ladder
| Role | Base Tone | Purpose |
|:---|:---|:---|
| `surface` | `#F6F7FB` | Crisp daylight scaffold canvas |
| `surfaceContainerLow` | `#FFFFFF` | Clean elevated cards with subtle `outlineVariant` hairline |
| `surfaceContainer` | `#EEF1F7` | Search pills, segmented tracks, and inner tonal wells |
| `surfaceContainerHigh` | `#E6EAF2` | Secondary interactive pills |

In Liquid Glass mode, scaffold, app bar, card, input, dialog, sheet, menu, and navigation surfaces use these roles with controlled transparency, fine inner and outer edges, and restrained depth. Soft ambient color washes sit behind the routes so glass reveals a deliberate background rather than an unpainted app window. High-frequency list cards use translucent fills and edge lighting without per-card blur; blur is kept to floating or transient surfaces to protect scrolling performance. Classic mode retains opaque surfaces and does not add the Liquid Glass canvas.

---

## Motion & Physics System

- **Tactile Press (`SpringPress`)**: Interruptible `SpringSimulation(mass: 1, stiffness: 640, damping: 38)` scaling to `0.968` with subtle specular highlight and drag cancellation.
- **Liquid Glass Navigation**: The selected bubble follows the tab spring (`SpringDescription(mass: 1, stiffness: 420, damping: 33)`), asymmetrically stretches along its travel direction, and carries a clipped backdrop blur, position-aware reflection sweep, layered highlight, and illuminated edge.
- **Spatial Page Transitions**: Interruptible slide transitions use a fast-out curve (`Cubic(0.22, 1.0, 0.36, 1.0)`), with reduced-motion settings bypassing the animation.
- **3D Flashcard Flip**: Interruptible `SpringSimulation(mass: 1, stiffness: 280, damping: 28)` perspective Y-rotation.
- **Zero Idle Tickers**: Decorative/status tickers (such as voice mic pulse and empty-state emblems) remain completely stopped when idle, and `FadeSlideIn` drops `Opacity`/`Transform` layers once settled.
- **Reduced Motion**: Theme, route, press, navigation, and flashcard animations honor the platform's disable-animations preference.

---

## Spacing & Grid System

ChemBuddy adheres to a strict 8-pixel base grid:
- space-1: 4px (micro-padding, badge insets)
- space-2: 8px (chip spacing, compact gaps)
- space-3: 12px (form field gaps, card sub-headers)
- space-4: 16px (standard card padding, screen gutters)
- space-5: 20px (screen margins, major section dividers)
- space-6: 24px (bottom nav clearance, section titles)
- space-8: 32px (hero bottom clearance, modal margins)

---

## Corner Radii
- radius-sm: 8px (badge chips and compact labels)
- radius-md: 18–20px (fields, chips, and compact controls)
- radius-lg: 22–26px (shared cards and controls)
- radius-xl: 28–32px (dialogs and modal sheets)
- radius-full: 999px (circular badges, pills, FABs)

---

## Typography Hierarchy
- Headings: Plus Jakarta Sans with compact, confident hierarchy
- Body: DM Sans for readable learning and reference content
- Math: TeX via flutter_math_fork

## Application-Wide Integration

The root appearance theme styles Material cards, app bars, dialogs, bottom sheets, text fields, navigation bars, chips, menus, tooltips, and floating action buttons. Shared `AppCard`, `GlowCard`, `EmptyState`, and `LiquidGlassContainer` components extend that system across feature screens, with common cards gaining gentle elevation and consistent specular edges. The ambient canvas is static and repaint-isolated; blur remains opt-in and bounded. The PDF document surface remains rendered by the PDF viewer; the theme applies to surrounding controls, not document pixels.

---

## Navigation Architecture (4 Flat + 1 Elevated Center)

```
[  Home  ]   [  Classes  ]   {  Ask AI  }   [  Library  ]   [  Profile  ]
  Tab 0         Tab 1           Center         Tab 3          Tab 4
```

1. Tab 0: Home
2. Tab 1: Classes & Attendance (Schedule + Attendance internal tabs)
3. Center Elevated: Ask ChemBuddy (AI Chemistry Companion)
4. Tab 3: Library (PDFs, Notes, Quizzes, Flashcard Decks)
5. Tab 4: Profile (Mastery Analytics, Weak Topics, Streak)
