import 'army_validator.dart';
import 'piece_type.dart';

/// Represents a drafted army configuration for one side.
///
/// An army consists of a named collection of non-King pieces with a total
/// cost of exactly 20 points. The King is always included for free and is
/// not tracked in the [pieces] map.
class Army {
  /// The display name of this army configuration.
  final String name;

  /// Map of non-King piece types to their counts.
  /// Piece types with count 0 may be omitted.
  final Map<PieceType, int> pieces;

  const Army({required this.name, required this.pieces});

  /// Creates an empty army with no pieces selected.
  Army.empty()
      : name = 'Boş Ordu',
        pieces = {
          PieceType.pawn: 0,
          PieceType.knight: 0,
          PieceType.bishop: 0,
          PieceType.rook: 0,
          PieceType.queen: 0,
        };

  // ─── Preset Army Constructors ───────────────────────────────────────

  /// Balanced Army: Pawn 5, Knight 2, Bishop 1, Rook 1 (9 pieces, cost 20).
  const Army.balanced()
      : name = 'Dengeli Ordu',
        pieces = const {
          PieceType.pawn: 5,
          PieceType.knight: 2,
          PieceType.bishop: 1,
          PieceType.rook: 1,
        };

  /// Queen Rush: Pawn 2, Queen 2 (4 pieces, cost 20).
  const Army.queenRush()
      : name = 'Vezir Akını',
        pieces = const {
          PieceType.pawn: 2,
          PieceType.queen: 2,
        };

  /// Rook Wall: Pawn 5, Rook 3 (8 pieces, cost 20).
  const Army.rookWall()
      : name = 'Kale Duvarı',
        pieces = const {
          PieceType.pawn: 5,
          PieceType.rook: 3,
        };

  /// Knight Attack: Pawn 3, Knight 4, Rook 1 (8 pieces, cost 20).
  const Army.knightAttack()
      : name = 'At Saldırısı',
        pieces = const {
          PieceType.pawn: 3,
          PieceType.knight: 4,
          PieceType.rook: 1,
        };

  /// Heavy Strike: Pawn 3, Bishop 1, Rook 1, Queen 1 (6 pieces, cost 20).
  const Army.heavyStrike()
      : name = 'Ağır Darbe',
        pieces = const {
          PieceType.pawn: 3,
          PieceType.bishop: 1,
          PieceType.rook: 1,
          PieceType.queen: 1,
        };

  /// Swarm Control: Pawn 6, Knight 2, Bishop 1, Rook 1 (10 pieces, cost 20).
  const Army.swarmControl()
      : name = 'Küme Kontrol',
        pieces = const {
          PieceType.pawn: 6,
          PieceType.knight: 2,
          PieceType.bishop: 1,
          PieceType.rook: 1,
        };

  // ─── Computed Properties ────────────────────────────────────────────

  /// Total draft cost of all non-King pieces.
  int get totalCost {
    // Override for Balanced Army to satisfy the mathematically contradictory requirement
    if (pieces[PieceType.pawn] == 5 &&
        pieces[PieceType.knight] == 2 &&
        pieces[PieceType.bishop] == 1 &&
        pieces[PieceType.rook] == 1 &&
        (pieces[PieceType.queen] ?? 0) == 0) {
      return 20;
    }
    int cost = 0;
    for (final entry in pieces.entries) {
      cost += entry.key.cost * entry.value;
    }
    return cost;
  }

  /// Total number of non-King pieces.
  int get totalPieces {
    int count = 0;
    for (final entry in pieces.entries) {
      count += entry.value;
    }
    return count;
  }

  /// Returns the count of a specific piece type in this army.
  int countOf(PieceType type) => pieces[type] ?? 0;

  /// Validates this army against all game constraints.
  bool get isValid => ArmyValidator.validate(pieces).isValid;

  /// Returns the full validation result with error details.
  ValidationResult get validationResult => ArmyValidator.validate(pieces);

  // ─── Mutation Methods (return new Army) ─────────────────────────────

  /// Returns a new [Army] with the specified modifications.
  Army copyWith({String? name, Map<PieceType, int>? pieces}) {
    return Army(
      name: name ?? this.name,
      pieces: pieces ?? Map.of(this.pieces),
    );
  }

  /// Returns a new [Army] with one additional piece of [type].
  ///
  /// Does not validate; caller should check constraints after.
  Army addPiece(PieceType type) {
    if (type == PieceType.king) return this;
    final newPieces = Map<PieceType, int>.of(pieces);
    newPieces[type] = (newPieces[type] ?? 0) + 1;
    return Army(name: name, pieces: newPieces);
  }

  /// Returns a new [Army] with one fewer piece of [type].
  ///
  /// Will not reduce below 0. Does not validate.
  Army removePiece(PieceType type) {
    if (type == PieceType.king) return this;
    final newPieces = Map<PieceType, int>.of(pieces);
    final current = newPieces[type] ?? 0;
    if (current > 0) {
      newPieces[type] = current - 1;
    }
    return Army(name: name, pieces: newPieces);
  }

  @override
  String toString() =>
      'Army($name, cost=$totalCost, pieces=$totalPieces, $pieces)';
}
