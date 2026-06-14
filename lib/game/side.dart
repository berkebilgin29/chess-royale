/// Represents the two sides in a chess2 game.
///
/// [player] is the human player (bottom of the board, rows 4-5).
/// [opponent] is the AI bot (top of the board, rows 0-1).
enum Side {
  player,
  opponent;

  /// Returns the opposing side.
  Side get opposite {
    switch (this) {
      case Side.player:
        return Side.opponent;
      case Side.opponent:
        return Side.player;
    }
  }

  /// Whether this side is the human player.
  bool get isPlayer => this == Side.player;

  /// Whether this side is the AI opponent.
  bool get isOpponent => this == Side.opponent;

  /// Turkish display name for UI.
  String get displayName {
    switch (this) {
      case Side.player:
        return 'Oyuncu';
      case Side.opponent:
        return 'Rakip';
    }
  }
}
