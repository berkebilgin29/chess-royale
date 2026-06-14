import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/widgets/piece_token.dart';

/// Opponent info card used in matchmaking or battle screen.
///
/// Similar to [PlayerCard] but with a hidden/revealed indicator
/// to represent fog-of-war uncertainty, and a burgundy opponent theme.
class OpponentCard extends StatelessWidget {
  /// Display name of the opponent.
  final String name;

  /// Elo/trophy rating.
  final int rating;

  /// Whether the opponent's army composition is revealed.
  final bool isRevealed;

  /// Current total material value on the board.
  final int materialValue;

  /// List of captured piece types the opponent has taken.
  final List<PieceType> capturedPieces;

  const OpponentCard({
    super.key,
    required this.name,
    required this.rating,
    this.isRevealed = false,
    this.materialValue = 0,
    this.capturedPieces = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.cardPaddingSmall,
        vertical: Chess2Theme.spacingS,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4C0F0F), Color(0xFF230707)],
        ),
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        border: Border.all(
          color: Chess2Theme.burgundy.withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: Chess2Theme.softShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: avatar, name, rating, material ──
          Row(
            children: [
              // Opponent avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFEF5350), Color(0xFFB71C1C)],
                  ),
                  border: Border.all(
                    color: const Color(0xFF7F0000),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.smart_toy_rounded,
                    size: 22,
                    color: Chess2Theme.cream,
                  ),
                ),
              ),
              const SizedBox(width: Chess2Theme.spacingM),
              // Name + rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Chess2Theme.titleSmall.copyWith(fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          size: 14,
                          color: Chess2Theme.opponentAccent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$rating',
                          style: Chess2Theme.bodySmall.copyWith(
                            color: Chess2Theme.opponentAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Hidden / revealed indicator
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius:
                      BorderRadius.circular(Chess2Theme.radiusRound),
                  border: Border.all(
                    color: isRevealed
                        ? Chess2Theme.emeraldLight.withValues(alpha: 0.4)
                        : Chess2Theme.opponentAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isRevealed
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      size: 14,
                      color: isRevealed
                          ? Chess2Theme.emeraldLight
                          : Chess2Theme.opponentAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isRevealed ? 'Görünür' : 'Gizli',
                      style: Chess2Theme.caption.copyWith(
                        color: isRevealed
                            ? Chess2Theme.emeraldLight
                            : Chess2Theme.opponentAccent,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // ── Material value + captured ──
          if (isRevealed || capturedPieces.isNotEmpty) ...[
            const SizedBox(height: Chess2Theme.spacingS),
            Row(
              children: [
                // Material value
                if (isRevealed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius:
                          BorderRadius.circular(Chess2Theme.radiusRound),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.diamond_rounded,
                          size: 12,
                          color: Chess2Theme.opponentAccent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$materialValue',
                          style: Chess2Theme.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (capturedPieces.isNotEmpty) ...[
                  const SizedBox(width: Chess2Theme.spacingS),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(Chess2Theme.radiusS),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: capturedPieces
                          .map(
                            (type) => Padding(
                              padding: const EdgeInsets.only(right: 2),
                              child: PieceToken(
                                pieceType: type,
                                side: Side.player,
                                size: 18,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
