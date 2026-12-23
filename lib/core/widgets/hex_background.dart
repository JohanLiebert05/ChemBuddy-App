import 'package:flutter/material.dart';

import '../theme/appearance.dart';

/// Calm Material 3 Expressive atmospheric canvas without busy grid overdraw.
class HexBackground extends StatelessWidget {
  const HexBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<HexBackground>() != null) {
      return child;
    }
    final colors = Theme.of(context).colorScheme;
    final glass = GlassTokens.of(context);
    final prism = PrismTokens.of(context);
    final isLight = colors.brightness == Brightness.light;
    final showAtmosphere =
        glass.liquidGlass && !MediaQuery.highContrastOf(context);
    final canvas = colors.surface.withValues(alpha: 1);
    final topWash = !showAtmosphere
        ? canvas
        : prism.enabled
        ? Color.alphaBlend(
            prism.colors.first.withValues(alpha: isLight ? .05 : .07),
            canvas,
          )
        : Color.alphaBlend(
            colors.primary.withValues(
              alpha: (glass.glow * (isLight ? .55 : .75)).clamp(0.0, 0.08),
            ),
            canvas,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.42, 1.0],
          colors: [topWash, canvas, canvas],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showAtmosphere)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('liquid-glass-atmosphere'),
                    painter: _GlassAtmospherePainter(
                      colors: [
                        prism.enabled ? prism.colors.first : colors.primary,
                        prism.enabled ? prism.colors.last : colors.tertiary,
                      ],
                      light: isLight,
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _GlassAtmospherePainter extends CustomPainter {
  const _GlassAtmospherePainter({required this.colors, required this.light});

  final List<Color> colors;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.length < 2) {
      return;
    }

    final bounds = Offset.zero & size;
    final opacity = light ? .075 : .11;
    for (final (index, alignment) in [
      (0, const Alignment(-.95, -1.05)),
      (1, const Alignment(1.0, .85)),
    ]) {
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = RadialGradient(
            center: alignment,
            radius: .95,
            colors: [
              colors[index].withValues(alpha: opacity),
              colors[index].withValues(alpha: opacity * .24),
              Colors.transparent,
            ],
            stops: const [0, .46, 1],
          ).createShader(bounds),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlassAtmospherePainter oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.colors.length != colors.length ||
      oldDelegate.colors.asMap().entries.any(
        (entry) => entry.value != colors[entry.key],
      );
}
