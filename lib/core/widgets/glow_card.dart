import 'expressive_motion.dart';

import 'package:flutter/material.dart';

import '../theme/appearance.dart';
import 'liquid_glass.dart';
import '../utils/haptics.dart';

/// Material 3 Expressive Container Card
///
/// Clean tonal surface, gentle rounded corners, responsive ink response,
/// with no jarring neon blur or unnecessary shadow bloat.
class GlowCard extends StatefulWidget {
  const GlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
    this.borderRadius = 20.0,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double borderRadius;
  final Color? backgroundColor;

  @override
  State<GlowCard> createState() => _GlowCardState();
}

class _GlowCardState extends State<GlowCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final glass = GlassTokens.of(context);
    final shadows = glass.liquidGlass && !MediaQuery.highContrastOf(context)
        ? [
            BoxShadow(
              color: colors.shadow.withValues(
                alpha: colors.brightness == Brightness.light ? .055 : .22,
              ),
              blurRadius: 18,
              spreadRadius: -5,
              offset: const Offset(0, 7),
            ),
          ]
        : const <BoxShadow>[];
    final interactive = widget.onTap != null;
    final hoverBorder = _hovered && interactive
        ? (widget.borderColor ?? colors.primary.withValues(alpha: 0.36))
        : widget.borderColor;

    final cardContent = LiquidGlassContainer(
      enableBlur: false,
      borderRadius: widget.borderRadius,
      shadows: shadows,
      backgroundColor: widget.backgroundColor,
      borderColor: hoverBorder,
      child: Material(
        color: Colors.transparent,
        child: SpringPress(
          child: InkWell(
            onTap: widget.onTap == null
                ? null
                : () {
                    AppHaptics.selection();
                    widget.onTap!();
                  },
            onHover: interactive
                ? (v) {
                    if (v != _hovered) setState(() => _hovered = v);
                  }
                : null,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Padding(
              padding: widget.padding,
              child: SizedBox(width: double.infinity, child: widget.child),
            ),
          ),
        ),
      ),
    );

    return cardContent;
  }
}

/// Material 3 Expressive Primary Action Button
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final glass = GlassTokens.of(context);
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: SpringPress(
        child: FilledButton(
          onPressed: loading || onPressed == null
              ? null
              : () {
                  AppHaptics.confirm();
                  onPressed!();
                },
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            disabledBackgroundColor: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(glass.liquidGlass ? 22 : 16),
            ),
            elevation: 0,
          ),
          child: loading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Cohesive Material 3 Expressive Section Header without emoji clutter
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.icon});

  final String text;
  final Widget? action;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cleanText = _stripDecorativeEmojis(text);
    final colors = Theme.of(context).colorScheme;

    final titleWidget = Text(
      cleanText,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (Theme.of(context).textTheme.titleLarge ?? const TextStyle())
          .copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w600,
            height: 1.28,
            letterSpacing: -0.25,
            color: colors.onSurface,
          ),
    );

    if (icon == null && action == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 20),
        child: titleWidget,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: colors.primary),
            const SizedBox(width: 8),
          ],
          Expanded(child: titleWidget),
          if (action != null) ...[
            const SizedBox(width: 8),
            action!,
          ],
        ],
      ),
    );
  }

  static String _stripDecorativeEmojis(String s) {
    return s
        .replaceAll(
          RegExp(
            r'[\u{1F300}-\u{1F9FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]',
            unicode: true,
          ),
          '',
        )
        .trim();
  }
}
