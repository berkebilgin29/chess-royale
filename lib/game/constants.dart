import 'army.dart';

/// Game-wide constants for chess2.
///
/// All magic numbers and configuration values are centralized here
/// to keep the rest of the codebase clean and maintainable.
class GameConstants {
  const GameConstants._();

  /// Board dimensions (6x6).
  static const int boardSize = 6;

  /// Total draft budget in points (must spend exactly this amount).
  static const int totalBudget = 20;

  /// Maximum number of non-King pieces allowed per army.
  static const int maxNonKingPieces = 11;

  /// Row indices for the player's placement zone (bottom 2 rows, 0-indexed from top).
  static const List<int> playerPlacementRows = [4, 5];

  /// Row indices for the opponent's placement zone (top 2 rows, 0-indexed from top).
  static const List<int> opponentPlacementRows = [0, 1];

  /// All six preset army configurations.
  static const List<Army> presetArmies = [
    Army.balanced(),
    Army.queenRush(),
    Army.rookWall(),
    Army.knightAttack(),
    Army.heavyStrike(),
    Army.swarmControl(),
  ];

  /// Pool of opponent display names.
  static const List<String> opponentNames = [
    'Bora',
    'Deniz',
    'Atlas',
    'Ege',
    'Kuzey',
    'Mert',
    'Arya',
    'Tuna',
    'Emir',
    'Kerem',
    'Lara',
    'Mira',
    'Can',
    'Alp',
    'Yaman',
    'Nova',
    'Leo',
    'Arda',
    'Toprak',
    'Derin',
  ];
}
