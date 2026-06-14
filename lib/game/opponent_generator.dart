import 'dart:math';

import 'army.dart';
import 'army_validator.dart';
import 'board_position.dart';
import 'board_state.dart';
import 'constants.dart';
import 'piece_type.dart';
import 'side.dart';

/// Holds the generated opponent's identity and army.
class OpponentProfile {
  /// Display name (e.g. "Bora", "Deniz").
  final String name;

  /// Fake Elo-style rating (800-1600).
  final int rating;

  /// The drafted army configuration.
  final Army army;

  const OpponentProfile({
    required this.name,
    required this.rating,
    required this.army,
  });

  @override
  String toString() => 'OpponentProfile($name, rating=$rating, army=${army.name})';
}

/// Generates random AI opponents with valid armies and board placements.
///
/// Picks from the preset armies and opponent name pool, generates a
/// random rating, then places the pieces in the top 2 rows using a
/// sensible formation (King back-center, pawns forward, heavies back).
class OpponentGenerator {
  const OpponentGenerator._();

  static final _rng = Random();

  /// Generates a random opponent profile.
  ///
  /// Picks a random name, random rating (800-1600), and a random
  /// preset army. Falls back to [Army.balanced] if validation fails.
  static OpponentProfile generateProfile([Random? rng]) {
    final random = rng ?? _rng;

    final name = GameConstants.opponentNames[
        random.nextInt(GameConstants.opponentNames.length)];
    final rating = 800 + random.nextInt(801); // 800..1600

    // Pick a random preset army.
    var army = GameConstants.presetArmies[
        random.nextInt(GameConstants.presetArmies.length)];

    // Validate; fallback to balanced if somehow invalid.
    if (!ArmyValidator.validate(army.pieces).isValid) {
      army = const Army.balanced();
    }

    return OpponentProfile(name: name, rating: rating, army: army);
  }

  /// Places the opponent's army on the board (top 2 rows).
  ///
  /// Formation strategy:
  /// - Row 0 (back rank): King near center, heavy pieces (Queen, Rook, Bishop)
  /// - Row 1 (front rank): Pawns and Knights forward
  /// - If overflow, remaining pieces fill empty spots in either row.
  ///
  /// Returns a new [BoardState] with opponent pieces placed.
  static BoardState placeOpponentArmy(
    BoardState state,
    Army army, [
    Random? rng,
  ]) {
    final random = rng ?? _rng;
    var newState = state;

    // Build the full piece list including the free King.
    final backRankPieces = <PieceType>[PieceType.king];
    final frontRankPieces = <PieceType>[];

    // Distribute pieces into back/front ranks.
    for (final entry in army.pieces.entries) {
      for (int i = 0; i < entry.value; i++) {
        switch (entry.key) {
          case PieceType.queen:
          case PieceType.rook:
          case PieceType.bishop:
            backRankPieces.add(entry.key);
            break;
          case PieceType.pawn:
          case PieceType.knight:
            frontRankPieces.add(entry.key);
            break;
          case PieceType.king:
            // King already added above.
            break;
        }
      }
    }

    // Shuffle each rank for variety, but keep King near center.
    backRankPieces.shuffle(random);
    frontRankPieces.shuffle(random);

    // Place King at center of back rank (col 2 or 3).
    backRankPieces.remove(PieceType.king);
    final kingCol = 2 + random.nextInt(2); // col 2 or 3

    newState = newState.placePiece(
      BoardPosition(0, kingCol),
      const BoardCell(pieceType: PieceType.king, side: Side.opponent),
    );

    // Collect available columns for back rank (excluding King's column).
    final availableBackCols = <int>[];
    for (int c = 0; c < GameConstants.boardSize; c++) {
      if (c != kingCol) availableBackCols.add(c);
    }
    availableBackCols.shuffle(random);

    // Place back rank pieces.
    int backIdx = 0;
    final overflow = <PieceType>[];
    for (final piece in backRankPieces) {
      if (backIdx < availableBackCols.length) {
        newState = newState.placePiece(
          BoardPosition(0, availableBackCols[backIdx]),
          BoardCell(pieceType: piece, side: Side.opponent),
        );
        backIdx++;
      } else {
        overflow.add(piece);
      }
    }

    // Collect available columns for front rank.
    final availableFrontCols = List.generate(GameConstants.boardSize, (c) => c);
    availableFrontCols.shuffle(random);

    // Place front rank pieces.
    int frontIdx = 0;
    for (final piece in frontRankPieces) {
      if (frontIdx < availableFrontCols.length) {
        newState = newState.placePiece(
          BoardPosition(1, availableFrontCols[frontIdx]),
          BoardCell(pieceType: piece, side: Side.opponent),
        );
        frontIdx++;
      } else {
        overflow.add(piece);
      }
    }

    // Place any overflow pieces in remaining empty spots.
    for (final piece in overflow) {
      final pos = _findEmptyOpponentSpot(newState, random);
      if (pos != null) {
        newState = newState.placePiece(
          pos,
          BoardCell(pieceType: piece, side: Side.opponent),
        );
      }
    }

    return newState;
  }

  /// Finds an empty position in the opponent's zone (rows 0-1).
  static BoardPosition? _findEmptyOpponentSpot(
    BoardState state, [
    Random? rng,
  ]) {
    final random = rng ?? _rng;
    final empty = <BoardPosition>[];
    for (final row in GameConstants.opponentPlacementRows) {
      for (int col = 0; col < GameConstants.boardSize; col++) {
        final pos = BoardPosition(row, col);
        if (state.cellAt(pos) == null) {
          empty.add(pos);
        }
      }
    }
    if (empty.isEmpty) return null;
    return empty[random.nextInt(empty.length)];
  }
}
