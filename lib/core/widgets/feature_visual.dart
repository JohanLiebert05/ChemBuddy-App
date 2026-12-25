import 'package:flutter/material.dart';

/// Centralized registry of bespoke editorial studio photography for ChemBuddy features.
class FeatureVisualAssets {
  const FeatureVisualAssets._();

  static const String organic = 'assets/features/feat_organic.jpg';
  static const String inorganic = 'assets/features/feat_inorganic.jpg';
  static const String curious = 'assets/features/feat_curious.jpg';
  static const String intuitionLab = 'assets/features/feat_intuition_lab.jpg';
  static const String examIntel = 'assets/features/feat_exam_intel.jpg';
  static const String spectroscopy = 'assets/features/feat_spectroscopy.jpg';
  static const String toolkit = 'assets/features/feat_toolkit.jpg';
  static const String pericyclic = 'assets/features/feat_pericyclic.jpg';
  static const String mechanisms = 'assets/features/feat_mechanisms.jpg';
  static const String flashcards = 'assets/features/feat_flashcards.jpg';
  static const String pdfLibrary = 'assets/features/feat_pdf_library.jpg';
  static const String periodicTable = 'assets/features/feat_periodic_table.jpg';
  static const String chemdraw = 'assets/features/feat_chemdraw.jpg';
  static const String classes = 'assets/features/feat_classes.jpg';

  // Existing curated editorial assets
  static const String newsletter = 'assets/newsletter/news_discoveries.jpg';
  static const String aiChemistry = 'assets/newsletter/news_ai_chemistry.jpg';
  static const String compounds = 'assets/newsletter/cur_medicine_discovery.jpg';
}

/// Tactile, DPR-cached rounded editorial photograph thumbnail for feature cards & lists.
class FeatureThumb extends StatelessWidget {
  const FeatureThumb({
    super.key,
    required this.asset,
    required this.fallbackIcon,
    this.size = 56,
    this.width,
    this.height,
    this.borderRadius = 15,
    this.accentColor,
  });

  final String asset;
  final IconData fallbackIcon;
  final double size;
  final double? width;
  final double? height;
  final double borderRadius;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;
    final w = width ?? size;
    final h = height ?? size;
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cacheW = (w * dpr * 1.35).round().clamp(96, 640);

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.08 : 0.24),
            blurRadius: 10,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isLight
              ? Colors.black.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.14),
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        asset,
        width: w,
        height: h,
        fit: BoxFit.cover,
        cacheWidth: cacheW,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: (accentColor ?? colors.primary).withValues(alpha: 0.14),
          child: Center(
            child: Icon(
              fallbackIcon,
              size: (w * 0.42).clamp(18, 26),
              color: accentColor ?? colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial horizontal studio photography banner for flagship feature cards and hubs.
class FeatureBannerStrip extends StatelessWidget {
  const FeatureBannerStrip({
    super.key,
    required this.asset,
    required this.fallbackIcon,
    this.height = 116,
    this.borderRadius = 18,
    this.badgeLabel,
    this.trailingCaption,
  });

  final String asset;
  final IconData fallbackIcon;
  final double height;
  final double borderRadius;
  final String? badgeLabel;
  final String? trailingCaption;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 2.75);

    return LayoutBuilder(
      builder: (context, constraints) {
        final logicalW = constraints.maxWidth.isFinite ? constraints.maxWidth : 420.0;
        final cacheW = (logicalW * dpr).round().clamp(320, 960);

        return Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: isLight
                  ? Colors.black.withValues(alpha: 0.07)
                  : Colors.white.withValues(alpha: 0.12),
              width: 0.8,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                cacheWidth: cacheW,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: colors.surfaceContainerHigh,
                  child: Center(
                    child: Icon(
                      fallbackIcon,
                      size: 32,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.08),
                      Colors.black.withValues(alpha: 0.52),
                    ],
                  ),
                ),
              ),
              if (badgeLabel != null || trailingCaption != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Row(
                    children: [
                      if (badgeLabel != null)
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.52),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                                width: 0.7,
                              ),
                            ),
                            child: Text(
                              badgeLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.15,
                              ),
                            ),
                          ),
                        ),
                      if (badgeLabel != null && trailingCaption != null)
                        const SizedBox(width: 8),
                      if (trailingCaption != null)
                        Expanded(
                          child: Text(
                            trailingCaption!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.90),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
