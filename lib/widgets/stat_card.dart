import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';

/// A small stat display card showing a large value number with a label below.
///
/// Used in profile, results, and summary screens.
class StatCard extends StatelessWidget {
  /// The stat value (number or short string).
  final String value;

  /// Label describing the stat.
  final String label;

  /// Accent color for the value text and subtle background tint.
  final Color? color;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = color ?? Chess2Theme.gold;

    return Container(
      constraints: const BoxConstraints(minWidth: 80),
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.cardPaddingSmall,
        vertical: Chess2Theme.spacingM,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: 0.12),
            accentColor.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Large value
          Text(
            value,
            style: Chess2Theme.statNumber.copyWith(
              color: accentColor,
            ),
          ),
          const SizedBox(height: Chess2Theme.spacingXS),
          // Label
          Text(
            label.toUpperCase(),
            style: Chess2Theme.statLabel,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
