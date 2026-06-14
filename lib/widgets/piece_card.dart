import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/widgets/piece_token.dart';

/// A glossy card for the Draft screen showing piece info and count controls.
///
/// Displays the piece token, name, cost badge, role text, and
/// a minus/count/plus control strip at the bottom.
class PieceCard extends StatelessWidget {
  /// The type of chess piece this card represents.
  final PieceType pieceType;

  /// Current count of this piece in the draft.
  final int count;

  /// Whether the piece-specific max count has been reached.
  final bool maxReached;

  /// Whether the army's total budget is full.
  final bool budgetFull;

  /// Callback to add one piece.
  final VoidCallback? onAdd;

  /// Callback to remove one piece.
  final VoidCallback? onRemove;

  const PieceCard({
    super.key,
    required this.pieceType,
    required this.count,
    this.maxReached = false,
    this.budgetFull = false,
    this.onAdd,
    this.onRemove,
  });

  bool get _canAdd => !maxReached && !budgetFull;
  bool get _canRemove => count > 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: Chess2Theme.cardGradient,
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        border: Border.all(
          color: const Color(0xFF241B18),
          width: 3.0,
        ),
        boxShadow: Chess2Theme.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Card body with piece info ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
              child: Row(
                children: [
                  // Piece token
                  PieceToken(
                    pieceType: pieceType,
                    side: Side.player,
                    size: 48,
                  ),
                  const SizedBox(width: Chess2Theme.spacingM),
                  // Name + role
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pieceType.displayName,
                          style: Chess2Theme.titleSmall.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pieceType.roleText,
                          style: Chess2Theme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  // Cost badge
                  _CostBadge(cost: pieceType.cost),
                ],
              ),
            ),
            // ── Divider ──
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            // ── Count controls ──
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Max count hint
                  Text(
                    'Maks: ${pieceType.maxCount}',
                    style: Chess2Theme.caption,
                  ),
                  // Controls
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CountButton(
                        icon: Icons.remove,
                        enabled: _canRemove,
                        onTap: onRemove,
                      ),
                      // Count display
                      Container(
                        width: 40,
                        alignment: Alignment.center,
                        child: Text(
                          '$count',
                          style: Chess2Theme.titleSmall.copyWith(
                            color: count > 0
                                ? Chess2Theme.gold
                                : Colors.white.withValues(alpha: 0.4),
                            fontSize: 18,
                          ),
                        ),
                      ),
                      _CountButton(
                        icon: Icons.add,
                        enabled: _canAdd,
                        onTap: onAdd,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gold circle badge showing piece cost.
class _CostBadge extends StatelessWidget {
  final int cost;

  const _CostBadge({required this.cost});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: Chess2Theme.goldButtonGradient,
        border: Border.all(
          color: const Color(0xFF241B18),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$cost',
          style: GoogleFonts.lilitaOne(
            fontSize: 16,
            color: const Color(0xFF241B18),
          ),
        ),
      ),
    );
  }
}

/// Small circular button for +/- controls.
class _CountButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;

  const _CountButton({
    required this.icon,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: Chess2Theme.animFast,
        opacity: enabled ? 1.0 : 0.35,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: enabled
                ? Chess2Theme.blueButtonGradient
                : const LinearGradient(
                    colors: [Color(0xFF888888), Color(0xFF555555)],
                  ),
            border: Border.all(
              color: const Color(0xFF241B18),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
