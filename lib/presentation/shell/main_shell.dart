import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/haptics.dart';
import '../../core/widgets/app_error_boundary.dart';
import '../../core/widgets/branding/chembuddy_logo.dart';
import '../../core/widgets/hex_background.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../core/theme/appearance.dart';
import '../../core/widgets/expressive_motion.dart';
import '../providers/app_providers.dart';
import '../screens/ask_chembuddy_screen.dart';
import '../screens/classes_hub_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/resources_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  final Set<int> _visited = {};
  static const _tabNames = [
    'Home',
    'Classes & Attendance',
    'Ask AI',
    'Library',
    'Profile',
  ];

  static const _tabs = [
    HomeScreen(), // 0: Home
    ClassesHubScreen(), // 1: Classes & Attendance
    AskChemBuddyScreen(), // 2: Ask AI
    ResourcesScreen(), // 3: Library
    ProfileScreen(), // 4: Profile
  ];

  void _goTo(int i) {
    final current = ref.read(shellTabProvider);
    final clamped = i.clamp(0, _tabs.length - 1);
    if (current == clamped) {
      return;
    }

    if (clamped == 2) {
      AppHaptics.confirm();
    } else {
      AppHaptics.selection();
    }
    ref.read(shellTabProvider.notifier).state = clamped;
  }

  @override
  Widget build(BuildContext context) {
    final rawIndex = ref.watch(shellTabProvider);
    final safeIndex = rawIndex.clamp(0, _tabs.length - 1);
    _visited.add(safeIndex);

    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 880;
    final content = _AnimatedFadeIndexedStack(
      index: safeIndex,
      children: [
        for (var i = 0; i < _tabs.length; i++)
          if (!_visited.contains(i))
            const SizedBox.shrink()
          else
            TickerMode(
              enabled: i == safeIndex,
              child: ExcludeFocus(
                excluding: i != safeIndex,
                child: RepaintBoundary(
                  child: AppErrorBoundary(
                    screenName: _tabNames[i],
                    child: useRail
                        ? Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1180),
                              child: _tabs[i],
                            ),
                          )
                        : _tabs[i],
                  ),
                ),
              ),
            ),
      ],
    );

    return HexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: useRail
              ? Row(
                  children: [
                    _LiquidGlassNavRail(
                      selectedIndex: safeIndex,
                      onTabSelected: _goTo,
                    ),
                    Expanded(child: content),
                  ],
                )
              : content,
        ),
        bottomNavigationBar:
            useRail || MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : _Material3ExpressiveNavBar(
                selectedIndex: safeIndex,
                onTabSelected: _goTo,
              ),
      ),
    );
  }
}

/// iOS + Pixel Material 3 Expressive Floating Capsule Navigation Bar
///
/// Uses spring-driven directional bubble deformation, reflective glass layers,
/// synchronized icon emphasis, and tactile press feedback.
class _Material3ExpressiveNavBar extends StatefulWidget {
  const _Material3ExpressiveNavBar({
    required this.selectedIndex,
    required this.onTabSelected,
  });
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  static const labels = ['Home', 'Classes', 'Ask AI', 'Library', 'Profile'];
  static const icons = [
    Icons.home_outlined,
    Icons.calendar_month_outlined,
    Icons.chat_bubble_outline_rounded,
    Icons.menu_book_outlined,
    Icons.person_outline_rounded,
  ];
  static const activeIcons = [
    Icons.home_rounded,
    Icons.calendar_month_rounded,
    Icons.chat_bubble_rounded,
    Icons.menu_book_rounded,
    Icons.person_rounded,
  ];

  @override
  State<_Material3ExpressiveNavBar> createState() =>
      _Material3ExpressiveNavBarState();
}

class _Material3ExpressiveNavBarState extends State<_Material3ExpressiveNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pillSpring = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(covariant _Material3ExpressiveNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      final target = widget.selectedIndex.toDouble();
      if (MediaQuery.disableAnimationsOf(context)) {
        _pillSpring.stop();
        _pillSpring.value = target;
      } else {
        _pillSpring.animateWith(
          SpringSimulation(
            const SpringDescription(mass: .9, stiffness: 350, damping: 29),
            _pillSpring.value,
            target,
            _pillSpring.velocity,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pillSpring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final prism = PrismTokens.of(context);
    final glass = GlassTokens.of(context);
    final liquidGlass = glass.liquidGlass;
    final isLight = colors.brightness == Brightness.light;
    final highContrast = MediaQuery.highContrastOf(context);
    final useGlass = !highContrast && (liquidGlass || glass.blur > 0);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final height =
        64.0 + (MediaQuery.textScalerOf(context).scale(11) - 11).clamp(0, 28);

    final activeFg = useGlass ? colors.primary : colors.onSecondaryContainer;
    final inactiveFg = colors.onSurfaceVariant.withValues(
      alpha: isLight ? 0.78 : 0.74,
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: LiquidGlassContainer(
        key: const ValueKey('main-shell-bottom-navigation'),
        margin: const EdgeInsets.symmetric(horizontal: 14),
        borderRadius: 34,
        blurSigma: 26,
        enableBlur: true,
        backgroundColor: useGlass
            ? (isLight
                ? Colors.white.withValues(alpha: 0.72)
                : const Color(0xFF141824).withValues(alpha: 0.68))
            : colors.surfaceContainer,
        borderColor: useGlass
            ? (isLight
                ? Colors.white.withValues(alpha: 0.88)
                : Colors.white.withValues(alpha: 0.18))
            : colors.outlineVariant.withValues(alpha: .42),
        borderWidth: useGlass ? 1.0 : 0.75,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isLight ? .08 : .34,
            ),
            blurRadius: 28,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
          if (useGlass)
            BoxShadow(
              color: colors.primary.withValues(alpha: isLight ? .08 : .14),
              blurRadius: 20,
              spreadRadius: -6,
              offset: const Offset(0, 4),
            ),
        ],
        padding: const EdgeInsets.all(5),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth =
                constraints.maxWidth / _Material3ExpressiveNavBar.labels.length;
            return SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _pillSpring,
                      builder: (context, _) => _LiquidGlassTabBubble(
                        position: _pillSpring.value,
                        velocity: _pillSpring.velocity,
                        itemWidth: itemWidth,
                        itemCount: _Material3ExpressiveNavBar.labels.length,
                        colors: colors,
                        prismColors: prism.colors,
                        liquidGlass: liquidGlass,
                        glassOpacity: glass.opacity,
                        reducedMotion: reduced,
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _pillSpring,
                    builder: (context, child) {
                      final position = _pillSpring.value
                          .clamp(
                            0.0,
                            (_Material3ExpressiveNavBar.labels.length - 1)
                                .toDouble(),
                          )
                          .toDouble();
                      return Row(
                        children: List.generate(
                          _Material3ExpressiveNavBar.labels.length,
                          (i) {
                            final selected = i == widget.selectedIndex;
                            final label = _Material3ExpressiveNavBar.labels[i];
                            final emphasis = (1 - (position - i).abs())
                                .clamp(0.0, 1.0)
                                .toDouble();
                            final icon = emphasis >= .5
                                ? _Material3ExpressiveNavBar.activeIcons[i]
                                : _Material3ExpressiveNavBar.icons[i];
                            final foreground = Color.lerp(
                              inactiveFg,
                              activeFg,
                              emphasis,
                            )!;
                            return Expanded(
                              child: Semantics(
                                button: true,
                                selected: selected,
                                label: label,
                                onTap: () => widget.onTabSelected(i),
                                child: ExcludeSemantics(
                                  child: SpringPress(
                                    pressedScale: .93,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => widget.onTabSelected(i),
                                        borderRadius: BorderRadius.circular(29),
                                        splashColor: colors.primary.withValues(
                                          alpha: 0.08,
                                        ),
                                        highlightColor: Colors.transparent,
                                        child: SizedBox(
                                          height: height,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Transform.scale(
                                                scale: 1 + .10 * emphasis,
                                                child: AnimatedSwitcher(
                                                  duration: duration,
                                                  switchInCurve:
                                                      kExpressiveCurve,
                                                  switchOutCurve:
                                                      Curves.easeInOut,
                                                  transitionBuilder:
                                                      (
                                                        child,
                                                        animation,
                                                      ) => FadeTransition(
                                                        opacity: animation,
                                                        child: ScaleTransition(
                                                          scale: Tween<double>(
                                                            begin: .82,
                                                            end: 1,
                                                          ).animate(animation),
                                                          child: child,
                                                        ),
                                                      ),
                                                  child: Icon(
                                                    icon,
                                                    key: ValueKey(icon),
                                                    size: 22,
                                                    color: foreground,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 3.5),
                                              Text(
                                                label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11 + .2 * emphasis,
                                                  letterSpacing: -.1,
                                                  fontWeight: FontWeight.lerp(
                                                    FontWeight.w500,
                                                    FontWeight.w700,
                                                    emphasis,
                                                  ),
                                                  color: foreground,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LiquidGlassTabBubble extends StatelessWidget {
  const _LiquidGlassTabBubble({
    required this.position,
    required this.velocity,
    required this.itemWidth,
    required this.itemCount,
    required this.colors,
    required this.prismColors,
    required this.liquidGlass,
    required this.glassOpacity,
    required this.reducedMotion,
  });

  final double position;
  final double velocity;
  final double itemWidth;
  final int itemCount;
  final ColorScheme colors;
  final List<Color> prismColors;
  final bool liquidGlass;
  final double glassOpacity;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final tokens = GlassTokens.of(context);
    final blurSigma = liquidGlass && !highContrast
        ? tokens.blur.clamp(0.0, 8.0).toDouble()
        : 0.0;
    final geometry = _LiquidBubbleGeometry(
      position: position,
      velocity: reducedMotion ? 0 : velocity,
      itemWidth: itemWidth,
      itemCount: itemCount,
      morph: liquidGlass && !reducedMotion,
    );
    final clipper = _LiquidBubbleClipper(geometry);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (blurSigma > 0)
          ClipPath(
            clipper: clipper,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: const ColoredBox(color: Colors.transparent),
            ),
          ),
        CustomPaint(
          key: const ValueKey('liquid-glass-tab-bubble'),
          painter: _LiquidBubblePainter(
            geometry: geometry,
            colors: colors,
            prismColors: prismColors,
            liquidGlass: liquidGlass,
            glassOpacity: glassOpacity,
            highContrast: highContrast,
          ),
          child: const SizedBox.expand(),
        ),
      ],
    );
  }
}

class _LiquidBubbleGeometry {
  const _LiquidBubbleGeometry({
    required this.position,
    required this.velocity,
    required this.itemWidth,
    required this.itemCount,
    required this.morph,
  });

  final double position;
  final double velocity;
  final double itemWidth;
  final int itemCount;
  final bool morph;

  double get direction => velocity.sign.toDouble();
  double get stretch =>
      morph ? (velocity.abs() / 5.5).clamp(0.0, 1.0).toDouble() : 0;
  double get sweepProgress {
    if (direction == 0) {
      return .5;
    }
    final fraction = position - position.floorToDouble();
    return (direction > 0 ? fraction : 1 - fraction).clamp(0.0, 1.0).toDouble();
  }

  Path path(Size size) {
    final width = math.max(0.0, itemWidth - 4).toDouble();
    final top = 2.0;
    final bottom = size.height - 2;
    final height = math.max(0.0, bottom - top).toDouble();
    if (width == 0 || height == 0 || itemCount == 0) {
      return Path();
    }

    final index = position.clamp(0.0, (itemCount - 1).toDouble()).toDouble();
    final centerX = (index + .5) * itemWidth;
    final amount = stretch;
    final direction = this.direction;
    final headExtension = width * .24 * amount;
    final tailPinch = height * .13 * amount;
    final rawLeft =
        centerX -
        width / 2 -
        (direction < 0 ? headExtension : 0) +
        (direction > 0 ? tailPinch : 0);
    final rawRight =
        centerX +
        width / 2 +
        (direction > 0 ? headExtension : 0) -
        (direction < 0 ? tailPinch : 0);
    final left = rawLeft.clamp(0.0, size.width).toDouble();
    final right = rawRight.clamp(left, size.width).toDouble();
    final headBulge = height * .14 * amount;
    final leftSide = (direction < 0 ? left - headBulge : left + tailPinch)
        .clamp(0.0, size.width)
        .toDouble();
    final rightSide = (direction > 0 ? right + headBulge : right - tailPinch)
        .clamp(leftSide, size.width)
        .toDouble();
    final middleY = (top + bottom) / 2;
    final radius = math.min(height / 2, (right - left) / 2).toDouble();

    return Path()
      ..moveTo(left + radius, top)
      ..cubicTo(
        left + radius * .4,
        top,
        right - radius * .4,
        top,
        right - radius,
        top,
      )
      ..cubicTo(
        right - radius * .2,
        top,
        rightSide,
        middleY - radius * .32,
        rightSide,
        middleY,
      )
      ..cubicTo(
        rightSide,
        middleY + radius * .32,
        right - radius * .2,
        bottom,
        right - radius,
        bottom,
      )
      ..cubicTo(
        right - radius * .4,
        bottom,
        left + radius * .4,
        bottom,
        left + radius,
        bottom,
      )
      ..cubicTo(
        left + radius * .2,
        bottom,
        leftSide,
        middleY + radius * .32,
        leftSide,
        middleY,
      )
      ..cubicTo(
        leftSide,
        middleY - radius * .32,
        left + radius * .2,
        top,
        left + radius,
        top,
      )
      ..close();
  }
}

class _LiquidBubbleClipper extends CustomClipper<Path> {
  const _LiquidBubbleClipper(this.geometry);

  final _LiquidBubbleGeometry geometry;

  @override
  Path getClip(Size size) => geometry.path(size);

  @override
  bool shouldReclip(covariant _LiquidBubbleClipper oldClipper) =>
      geometry.position != oldClipper.geometry.position ||
      geometry.velocity != oldClipper.geometry.velocity ||
      geometry.itemWidth != oldClipper.geometry.itemWidth ||
      geometry.morph != oldClipper.geometry.morph;
}

class _LiquidBubblePainter extends CustomPainter {
  const _LiquidBubblePainter({
    required this.geometry,
    required this.colors,
    required this.prismColors,
    required this.liquidGlass,
    required this.glassOpacity,
    required this.highContrast,
  });

  final _LiquidBubbleGeometry geometry;
  final ColorScheme colors;
  final List<Color> prismColors;
  final bool liquidGlass;
  final double glassOpacity;
  final bool highContrast;

  @override
  void paint(Canvas canvas, Size size) {
    final path = geometry.path(size);
    final bounds = path.getBounds();
    if (bounds.isEmpty) {
      return;
    }
    final light = colors.brightness == Brightness.light;
    final glass = liquidGlass && !highContrast;
    canvas.drawShadow(
      path,
      colors.shadow.withValues(alpha: light ? .16 : .36),
      glass ? 8 : 2,
      true,
    );

    final tint = prismColors.length >= 3 ? prismColors[0] : colors.primary;
    final fill = Paint();
    if (glass) {
      final fillOpacity = (glassOpacity * .56).clamp(.32, .52).toDouble();
      fill.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: fillOpacity * (light ? .78 : .52)),
          Color.alphaBlend(
            tint.withValues(alpha: light ? .10 : .18),
            colors.secondaryContainer.withValues(alpha: fillOpacity),
          ),
          Color.alphaBlend(
            (prismColors.length >= 3 ? prismColors[2] : colors.primary)
                .withValues(alpha: light ? .12 : .20),
            colors.surfaceContainerHigh.withValues(
              alpha: fillOpacity * (light ? .78 : .92),
            ),
          ),
        ],
        stops: const [0, .46, 1],
      ).createShader(bounds);
    } else {
      fill.color = colors.secondaryContainer;
    }
    canvas.drawPath(path, fill);

    if (glass) {
      canvas.save();
      canvas.clipPath(path);
      final motion = geometry.stretch;
      final direction = geometry.direction;
      final reflectionCenter = Offset(
        bounds.left + bounds.width * (.20 + geometry.sweepProgress * .60),
        bounds.top + bounds.height * .24,
      );
      final reflectionRect = Rect.fromCenter(
        center: reflectionCenter,
        width: bounds.width * .58,
        height: bounds.height * .54,
      );
      canvas.drawOval(
        reflectionRect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: light ? .38 : .22),
              Colors.white.withValues(alpha: light ? .12 : .07),
              Colors.transparent,
            ],
            stops: const [0, .52, 1],
          ).createShader(reflectionRect),
      );
      final sweepRect = Rect.fromCenter(
        center: Offset(reflectionCenter.dx, bounds.center.dy),
        width: math.max(8, bounds.width * .17).toDouble(),
        height: bounds.height * .80,
      );
      canvas.save();
      canvas.translate(sweepRect.center.dx, sweepRect.center.dy);
      canvas.rotate(direction * motion * .18);
      final localSweepRect = Rect.fromCenter(
        center: Offset.zero,
        width: sweepRect.width,
        height: sweepRect.height,
      );
      canvas.drawOval(
        localSweepRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: light ? .34 : .20),
              Colors.transparent,
              Colors.white.withValues(alpha: light ? .12 : .07),
            ],
          ).createShader(localSweepRect),
      );
      canvas.restore();
      final sheen = Path()
        ..moveTo(bounds.left + bounds.height * .55, bounds.top + 2)
        ..quadraticBezierTo(
          bounds.center.dx,
          bounds.top - bounds.height * .02,
          bounds.right - bounds.height * .55,
          bounds.top + 2,
        );
      canvas.drawPath(
        sheen,
        Paint()
          ..color = Colors.white.withValues(alpha: light ? .86 : .58)
          ..strokeWidth = 1.15
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();
    }

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = highContrast ? 1.5 : 1.05
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: glass
            ? [
                Colors.white.withValues(alpha: light ? .96 : .66),
                Colors.white.withValues(alpha: light ? .48 : .22),
                tint.withValues(alpha: light ? .34 : .48),
              ]
            : [
                colors.outline.withValues(alpha: .85),
                colors.outline.withValues(alpha: .85),
              ],
      ).createShader(bounds);
    canvas.drawPath(path, outline);
  }

  @override
  bool shouldRepaint(covariant _LiquidBubblePainter oldDelegate) =>
      geometry.position != oldDelegate.geometry.position ||
      geometry.velocity != oldDelegate.geometry.velocity ||
      geometry.itemWidth != oldDelegate.geometry.itemWidth ||
      geometry.itemCount != oldDelegate.geometry.itemCount ||
      geometry.morph != oldDelegate.geometry.morph ||
      colors != oldDelegate.colors ||
      !listEquals(prismColors, oldDelegate.prismColors) ||
      liquidGlass != oldDelegate.liquidGlass ||
      glassOpacity != oldDelegate.glassOpacity ||
      highContrast != oldDelegate.highContrast;
}

/// Desktop/tablet Liquid Glass navigation rail for wide viewports (≥ 880px).
class _LiquidGlassNavRail extends StatelessWidget {
  const _LiquidGlassNavRail({
    required this.selectedIndex,
    required this.onTabSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
      child: LiquidGlassContainer(
        borderRadius: 30,
        blurSigma: 20,
        enableBlur: true,
        backgroundColor: colors.surfaceContainer,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: SizedBox(
          width: 78,
          child: Column(
            children: [
              const ChemBuddyLogo(size: 46, animated: true, showBadge: true),
              const SizedBox(height: 18),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    for (
                      var i = 0;
                      i < _Material3ExpressiveNavBar.labels.length;
                      i++
                    )
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _RailItem(
                          label: _Material3ExpressiveNavBar.labels[i],
                          icon: _Material3ExpressiveNavBar.icons[i],
                          activeIcon: _Material3ExpressiveNavBar.activeIcons[i],
                          selected: i == selectedIndex,
                          duration: duration,
                          onTap: () => onTabSelected(i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SpringPress(
          pressedScale: .94,
          child: AnimatedContainer(
            duration: duration,
            curve: kExpressiveCurve,
            decoration: BoxDecoration(
              gradient: selected
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: colors.brightness == Brightness.light
                          ? [
                              Colors.white.withValues(alpha: 0.90),
                              colors.primary.withValues(alpha: 0.12),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.16),
                              colors.primary.withValues(alpha: 0.22),
                            ],
                    )
                  : null,
              border: selected
                  ? Border.all(
                      color: Colors.white.withValues(
                        alpha: colors.brightness == Brightness.light ? 0.9 : 0.2,
                      ),
                      width: 0.8,
                    )
                  : null,
              borderRadius: BorderRadius.circular(20),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: 68,
                height: 58,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      selected ? activeIcon : icon,
                      size: 22,
                      color: selected
                          ? colors.onSecondaryContainer
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? colors.onSecondaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Retains tab state with direction-aware expressive glide, without full-page
/// opacity layer allocation or scaling text during navigation.
class _AnimatedFadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;

  const _AnimatedFadeIndexedStack({
    required this.index,
    required this.children,
  });

  @override
  State<_AnimatedFadeIndexedStack> createState() =>
      _AnimatedFadeIndexedStackState();
}

class _AnimatedFadeIndexedStackState extends State<_AnimatedFadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  int _activeChildIndex = 0;

  @override
  void initState() {
    super.initState();
    _activeChildIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(.016, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: kExpressiveCurve));
    _controller.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant _AnimatedFadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != _activeChildIndex) {
      final direction = widget.index > _activeChildIndex ? 1.0 : -1.0;
      _activeChildIndex = widget.index;
      _slideAnimation = Tween<Offset>(
        begin: Offset(.016 * direction, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _controller, curve: kExpressiveCurve));
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: IndexedStack(index: _activeChildIndex, children: widget.children),
    );
  }
}
