/// Represents a position on the 6x6 chess2 board.
///
/// Coordinates are 0-indexed from the top-left corner:
/// - Row 0 is the top row (opponent's back rank)
/// - Row 5 is the bottom row (player's back rank)
/// - Col 0 is the leftmost column
/// - Col 5 is the rightmost column
class BoardPosition {
  /// Row index (0 = top, 5 = bottom).
  final int row;

  /// Column index (0 = left, 5 = right).
  final int col;

  const BoardPosition(this.row, this.col);

  /// Whether this position is within the 6x6 board bounds.
  bool get isValid => row >= 0 && row < 6 && col >= 0 && col < 6;

  /// Whether this position is in the player's placement zone (rows 4-5).
  bool get isPlayerZone => row >= 4 && row <= 5;

  /// Whether this position is in the opponent's placement zone (rows 0-1).
  bool get isOpponentZone => row >= 0 && row <= 1;

  /// Whether this position is in the neutral middle zone (rows 2-3).
  bool get isNeutralZone => row >= 2 && row <= 3;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoardPosition && row == other.row && col == other.col;

  @override
  int get hashCode => row.hashCode ^ (col.hashCode * 31);

  @override
  String toString() => 'BoardPosition($row, $col)';
}
