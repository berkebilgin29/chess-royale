import 'dart:math';

import 'board_state.dart';

import 'move_data.dart';
import 'piece_type.dart';
import 'side.dart';

/// AI logic for the opponent bot in chess2.
///
/// Evaluates all legal moves and picks the best one according to
/// a priority system:
/// 1. Capture the player's King (instant win).
/// 2. Capture the highest-value enemy piece available.
/// 3. Advance a piece toward the player's side of the board.
/// 4. Random legal move as fallback.
///
/// A small randomness factor is applied so the bot doesn't always
/// play identically in the same position.
class BotAI {
  const BotAI._();

  static final _rng = Random();

  /// Returns the best move for the opponent, or null if no legal moves exist.
  ///
  /// The bot always plays as [Side.opponent]. This method never returns
  /// an illegal move and never captures its own pieces.
  static MoveData? getBestMove(BoardState state, [Random? rng]) {
    final random = rng ?? _rng;
    final allMoves = state.getAllLegalMoves(Side.opponent);

    if (allMoves.isEmpty) return null;

    // ── Priority 1: Capture the highest-value enemy piece ────────────
    final captures = allMoves.where((m) => m.isCapture).toList();
    if (captures.isNotEmpty) {
      // Sort by captured piece value (descending).
      captures.sort((a, b) =>
          b.capturedPiece!.cost.compareTo(a.capturedPiece!.cost));

      final bestCaptureValue = captures.first.capturedPiece!.cost;
      final bestCaptures = captures
          .where((m) => m.capturedPiece!.cost == bestCaptureValue)
          .toList();

      // 85% chance to pick the best capture; 15% chance for a random one.
      if (random.nextDouble() < 0.85) {
        return bestCaptures[random.nextInt(bestCaptures.length)];
      }
      // Fall through to lower priorities with 15% chance.
    }

    // ── Priority 3: Advance toward the player's side ─────────────────
    // Opponent pieces advance by increasing their row number (moving down).
    final advancingMoves = allMoves
        .where((m) => m.to.row > m.from.row)
        .toList();

    if (advancingMoves.isNotEmpty && random.nextDouble() < 0.70) {
      // Prefer moves that advance the most.
      advancingMoves.sort((a, b) {
        final advA = a.to.row - a.from.row;
        final advB = b.to.row - b.from.row;
        return advB.compareTo(advA);
      });

      // Pick from the top advancing moves with some randomness.
      final topCount = (advancingMoves.length * 0.4).ceil().clamp(1, advancingMoves.length);
      return advancingMoves[random.nextInt(topCount)];
    }

    // ── Priority 4: Random legal move ────────────────────────────────
    return allMoves[random.nextInt(allMoves.length)];
  }
}
