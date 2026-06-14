import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_stroke_text.dart';

/// A styled container panel with gradient background, gold border,
/// and optional title ribbon.
///
/// Used as the base card/frame throughout the chess2 UI.
class Chess2Panel extends StatelessWidget {
  /// Content widget inside the panel.
  final Widget child;

  /// Optional title displayed in a ribbon bar at the top.
  final String? title;

  /// Inner padding. Defaults to [Chess2Theme.cardPadding].
  final EdgeInsetsGeometry? padding;

  /// Background gradient. Defaults to [Chess2Theme.panelGradient].
  final LinearGradient? gradient;

  const Chess2Panel({
    super.key,
    required this.child,
    this.title,
    this.padding,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradient ?? Chess2Theme.panelGradient;
    final effectivePadding =
        padding ?? const EdgeInsets.all(Chess2Theme.cardPadding);

    return Container(
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        border: Border.all(
          color: const Color(0xFF241B18),
          width: 3.5,
        ),
        boxShadow: Chess2Theme.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) _TitleRibbon(title: title!),
            Padding(
              padding: effectivePadding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// A decorative title ribbon bar with a subtle gradient accent.
class _TitleRibbon extends StatelessWidget {
  final String title;

  const _TitleRibbon({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.cardPadding,
        vertical: Chess2Theme.spacingS,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2A4A7F), Color(0xFF1B3A6B)],
        ),
        border: Border(
          bottom: BorderSide(
            color: Chess2Theme.gold.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Small gold diamond accent
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: Chess2Theme.spacingS),
            decoration: BoxDecoration(
              color: Chess2Theme.gold,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Chess2Theme.gold.withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          Chess2StrokeText(
            title.toUpperCase(),
            fontSize: 14,
            fillColor: Chess2Theme.gold,
            outlineColor: const Color(0xFF241B18),
            strokeWidth: 4.0,
          ),
        ],
      ),
    );
  }
}
