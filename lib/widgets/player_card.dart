import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/widgets/piece_token.dart';

/// Horizontal player info bar for the battle screen.
///
/// Shows avatar circle, player name, rating/trophy, material value,
/// and a row of captured piece tokens.
class PlayerCard extends StatelessWidget {
  /// Display name of the player.
  final String name;

  /// Elo/trophy rating.
  final int rating;

  /// Current total material value on the board.
  final int materialValue;

  /// List of captured pieces (pieceType, side of the captured piece).
  final List<PieceType> capturedPieces;

  /// Whether this is the human player (true) or opponent (false).
  /// Affects avatar color and layout direction.
  final bool isPlayer;

  /// Avatar index for selecting a placeholder avatar color.
  final int avatarIndex;

  const PlayerCard({
    super.key,
    required this.name,
    required this.rating,
    this.materialValue = 0,
    this.capturedPieces = const [],
    this.isPlayer = true,
    this.avatarIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.cardPadding,
        vertical: Chess2Theme.spacingM,
      ),
      decoration: BoxDecoration(
        gradient: isPlayer
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF162A4A), Color(0xFF0D1B3E)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4C0F0F), Color(0xFF230707)],
              ),
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadiusLarge),
        border: Border.all(
          color: isPlayer
              ? Chess2Theme.gold.withValues(alpha: 0.35)
              : Chess2Theme.crimson.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: Chess2Theme.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Top row: avatar, name, rating, material ──
          Row(
            children: [
              // Avatar circle with golden/red ring
              _AvatarCircle(
                index: avatarIndex,
                isPlayer: isPlayer,
              ),
              const SizedBox(width: Chess2Theme.spacingM),
              // Name + rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Chess2Theme.titleSmall.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.emoji_events_rounded,
                          size: 13,
                          color: isPlayer ? Chess2Theme.gold : Chess2Theme.crimson,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$rating',
                          style: Chess2Theme.bodySmall.copyWith(
                            color: isPlayer ? Chess2Theme.gold : Chess2Theme.crimson,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Material value badge (looks like diamonds)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius:
                      BorderRadius.circular(Chess2Theme.radiusRound),
                  border: Border.all(
                    color: isPlayer
                        ? Chess2Theme.gold.withValues(alpha: 0.2)
                        : Chess2Theme.crimson.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.diamond_rounded,
                      size: 13,
                      color: isPlayer ? Chess2Theme.gold : Chess2Theme.crimson,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$materialValue',
                      style: Chess2Theme.bodySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // ── Captured pieces row ──
          if (capturedPieces.isNotEmpty) ...[
            const SizedBox(height: Chess2Theme.spacingM),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Esirler: ',
                    style: Chess2Theme.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Wrap(
                      spacing: 3,
                      runSpacing: 3,
                      children: capturedPieces.map(
                        (type) => PieceToken(
                          pieceType: type,
                          // Captured pieces shown in the opponent's color
                          // since the player captured them FROM the opponent
                          side: isPlayer ? Side.opponent : Side.player,
                          size: 20,
                        ),
                      ).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A circular avatar with gradient coloring.
class _AvatarCircle extends StatelessWidget {
  final int index;
  final bool isPlayer;

  const _AvatarCircle({
    required this.index,
    required this.isPlayer,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColors = isPlayer
        ? [const Color(0xFFFFD54F), const Color(0xFFFF8F00)]
        : [const Color(0xFFEF5350), const Color(0xFFC62828)];

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: avatarColors,
        ),
        border: Border.all(
          color: isPlayer ? Chess2Theme.gold : Chess2Theme.crimson,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          isPlayer ? Icons.person_rounded : Icons.smart_toy_rounded,
          size: 22,
          color: isPlayer ? Chess2Theme.darkNavy : Colors.white,
        ),
      ),
    );
  }
}
