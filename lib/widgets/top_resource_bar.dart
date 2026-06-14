import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';

/// A top bar that shows the player's name, rating, and a trophy icon.
///
/// Styled as a semi-transparent overlay bar designed to sit at the
/// very top of menu screens (inside SafeArea).
class TopResourceBar extends StatelessWidget {
  /// The player's display name.
  final String playerName;

  /// The player's Elo-style rating.
  final int rating;

  /// Optional callback when the profile area is tapped.
  final VoidCallback? onProfileTap;

  const TopResourceBar({
    super.key,
    required this.playerName,
    required this.rating,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingL,
        vertical: Chess2Theme.spacingS,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingL,
        vertical: Chess2Theme.spacingM,
      ),
      decoration: BoxDecoration(
        gradient: Chess2Theme.panelGradient,
        borderRadius: BorderRadius.circular(Chess2Theme.radiusL),
        border: Border.all(
          color: Chess2Theme.goldDark.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: Chess2Theme.softShadow,
      ),
      child: GestureDetector(
        onTap: onProfileTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: [
            // Avatar circle
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Chess2Theme.goldButtonGradient,
                boxShadow: [
                  BoxShadow(
                    color: Chess2Theme.gold.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.person,
                  color: Chess2Theme.darkNavy,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: Chess2Theme.spacingM),
            // Name & rating
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    playerName,
                    style: Chess2Theme.titleSmall.copyWith(fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.emoji_events,
                        color: Chess2Theme.gold,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$rating',
                        style: Chess2Theme.goldText.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Trophy / rating badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Chess2Theme.gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
                border: Border.all(
                  color: Chess2Theme.gold.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star,
                    color: Chess2Theme.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _ratingTier(rating),
                    style: Chess2Theme.bodySmall.copyWith(
                      color: Chess2Theme.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Returns a short tier label based on rating range.
  static String _ratingTier(int rating) {
    if (rating >= 1600) return 'Usta';
    if (rating >= 1400) return 'Elit';
    if (rating >= 1200) return 'Tecrübeli';
    if (rating >= 1000) return 'Savaşçı';
    if (rating >= 800) return 'Çırak';
    return 'Acemi';
  }
}
