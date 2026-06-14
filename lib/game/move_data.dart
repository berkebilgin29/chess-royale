import 'board_position.dart';
import 'piece_type.dart';
import 'side.dart';

/// Represents a single move in a chess2 game.
///
/// Stores the source and destination positions, the piece type that moved,
/// which side made the move, and optionally which piece was captured.
class MoveData {
  /// The starting position of the piece.
  final BoardPosition from;

  /// The destination position of the piece.
  final BoardPosition to;

  /// The type of piece that is moving.
  final PieceType pieceType;

  /// Which side is making this move.
  final Side side;

  /// The type of piece captured at the destination, if any.
  final PieceType? capturedPiece;

  const MoveData({
    required this.from,
    required this.to,
    required this.pieceType,
    required this.side,
    this.capturedPiece,
  });

  /// Whether this move captures an enemy piece.
  bool get isCapture => capturedPiece != null;

  /// Whether this move captures the enemy King (game-ending move).
  bool get isKingCapture => capturedPiece == PieceType.king;

  @override
  String toString() =>
      'MoveData(${pieceType.displayName} $from → $to'
      '${isCapture ? ", captures ${capturedPiece!.displayName}" : ""})';
}
