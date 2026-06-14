import 'board_position.dart';
import 'board_state.dart';
import 'constants.dart';
import 'piece_type.dart';
import 'side.dart';

/// Contains static methods for computing legal moves on a chess2 board.
///
/// Implements movement rules for all six piece types on the 6x6 board.
/// No castling, no en passant, no pawn promotion.
class MoveRules {
  const MoveRules._();

  /// Returns all legal destination squares for the piece at [position].
  ///
  /// Returns an empty list if:
  /// - The position is invalid or empty
  /// - The piece has no legal moves
  static List<BoardPosition> getLegalMoves(
    BoardState state,
    BoardPosition position,
  ) {
    final cell = state.cellAt(position);
    if (cell == null) return const [];

    switch (cell.pieceType) {
      case PieceType.pawn:
        return _pawnMoves(state, position, cell.side);
      case PieceType.knight:
        return _knightMoves(state, position, cell.side);
      case PieceType.bishop:
        return _bishopMoves(state, position, cell.side);
      case PieceType.rook:
        return _rookMoves(state, position, cell.side);
      case PieceType.queen:
        return _queenMoves(state, position, cell.side);
      case PieceType.king:
        return _kingMoves(state, position, cell.side);
    }
  }

  // ─── Pawn ───────────────────────────────────────────────────────────

  /// Pawn movement:
  /// - Player pawns move UP (row - 1), opponent pawns move DOWN (row + 1).
  /// - Move forward one square if unoccupied.
  /// - Capture diagonally forward one square if occupied by enemy.
  /// - No two-square initial move, no en passant, no promotion.
  static List<BoardPosition> _pawnMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
  ) {
    final moves = <BoardPosition>[];
    final direction = side == Side.player ? -1 : 1;

    // Forward move (non-capture).
    final forward = BoardPosition(pos.row + direction, pos.col);
    if (forward.isValid && state.cellAt(forward) == null) {
      moves.add(forward);
    }

    // Diagonal captures.
    for (final dc in [-1, 1]) {
      final diag = BoardPosition(pos.row + direction, pos.col + dc);
      if (!diag.isValid) continue;
      final target = state.cellAt(diag);
      if (target != null && target.side != side) {
        moves.add(diag);
      }
    }

    return moves;
  }

  // ─── Knight ─────────────────────────────────────────────────────────

  /// Knight movement:
  /// - Standard L-shape (2+1 in any combination).
  /// - Can jump over other pieces.
  /// - Cannot land on own pieces.
  static List<BoardPosition> _knightMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
  ) {
    const offsets = [
      [-2, -1], [-2, 1],
      [-1, -2], [-1, 2],
      [ 1, -2], [ 1, 2],
      [ 2, -1], [ 2, 1],
    ];

    final moves = <BoardPosition>[];
    for (final offset in offsets) {
      final dest = BoardPosition(pos.row + offset[0], pos.col + offset[1]);
      if (!dest.isValid) continue;
      final target = state.cellAt(dest);
      if (target == null || target.side != side) {
        moves.add(dest);
      }
    }
    return moves;
  }

  // ─── Bishop ─────────────────────────────────────────────────────────

  /// Bishop movement:
  /// - Slides diagonally in all four directions until blocked.
  /// - Can capture the first enemy piece encountered.
  /// - Cannot jump over pieces.
  static List<BoardPosition> _bishopMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
  ) {
    return _slidingMoves(state, pos, side, _diagonalDirections);
  }

  // ─── Rook ───────────────────────────────────────────────────────────

  /// Rook movement:
  /// - Slides in straight lines (horizontal/vertical) until blocked.
  /// - Can capture the first enemy piece encountered.
  /// - Cannot jump over pieces.
  static List<BoardPosition> _rookMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
  ) {
    return _slidingMoves(state, pos, side, _straightDirections);
  }

  // ─── Queen ──────────────────────────────────────────────────────────

  /// Queen movement:
  /// - Combines Rook + Bishop (slides straight and diagonally).
  static List<BoardPosition> _queenMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
  ) {
    return _slidingMoves(state, pos, side, _allDirections);
  }

  // ─── King ───────────────────────────────────────────────────────────

  /// King movement:
  /// - One square in any direction (8 possible squares).
  /// - Cannot move onto own pieces.
  /// - No castling in chess2.
  static List<BoardPosition> _kingMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
  ) {
    final moves = <BoardPosition>[];
    for (final dir in _allDirections) {
      final dest = BoardPosition(pos.row + dir[0], pos.col + dir[1]);
      if (!dest.isValid) continue;
      final target = state.cellAt(dest);
      if (target == null || target.side != side) {
        moves.add(dest);
      }
    }
    return moves;
  }

  // ─── Sliding Helpers ────────────────────────────────────────────────

  /// Generic sliding movement used by Bishop, Rook, and Queen.
  ///
  /// For each direction, slides one square at a time until hitting the
  /// board edge, a friendly piece (stops before), or an enemy piece
  /// (includes that square, then stops).
  static List<BoardPosition> _slidingMoves(
    BoardState state,
    BoardPosition pos,
    Side side,
    List<List<int>> directions,
  ) {
    final moves = <BoardPosition>[];
    for (final dir in directions) {
      int r = pos.row + dir[0];
      int c = pos.col + dir[1];
      while (r >= 0 && r < GameConstants.boardSize &&
             c >= 0 && c < GameConstants.boardSize) {
        final dest = BoardPosition(r, c);
        final target = state.cellAt(dest);
        if (target == null) {
          // Empty square — can move here and keep sliding.
          moves.add(dest);
        } else if (target.side != side) {
          // Enemy piece — can capture, but stop sliding.
          moves.add(dest);
          break;
        } else {
          // Friendly piece — blocked, stop sliding.
          break;
        }
        r += dir[0];
        c += dir[1];
      }
    }
    return moves;
  }

  /// Diagonal direction offsets (for Bishop).
  static const _diagonalDirections = [
    [-1, -1], [-1, 1],
    [ 1, -1], [ 1, 1],
  ];

  /// Straight direction offsets (for Rook).
  static const _straightDirections = [
    [-1,  0], [ 1, 0],
    [ 0, -1], [ 0, 1],
  ];

  /// All eight direction offsets (for Queen and King).
  static const _allDirections = [
    [-1, -1], [-1, 0], [-1, 1],
    [ 0, -1],          [ 0, 1],
    [ 1, -1], [ 1, 0], [ 1, 1],
  ];
}
