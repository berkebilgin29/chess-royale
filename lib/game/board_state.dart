import 'board_position.dart';
import 'constants.dart';
import 'move_data.dart';
import 'move_rules.dart';
import 'piece_type.dart';
import 'side.dart';

/// Represents a single cell on the board containing a piece.
///
/// A cell is either empty (null in the grid) or contains exactly one
/// piece identified by its [pieceType] and owning [side].
class BoardCell {
  /// The type of piece occupying this cell.
  final PieceType pieceType;

  /// Which side owns this piece.
  final Side side;

  const BoardCell({required this.pieceType, required this.side});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoardCell &&
          pieceType == other.pieceType &&
          side == other.side;

  @override
  int get hashCode => pieceType.hashCode ^ side.hashCode;

  @override
  String toString() => 'BoardCell(${side.displayName} ${pieceType.displayName})';
}

/// The complete state of a chess2 game board.
///
/// Holds the 6x6 grid of cells, whose turn it is, move history,
/// captured piece lists, and game-over status. All mutation methods
/// return a new [BoardState] (immutable style).
class BoardState {
  /// 6x6 grid. `grid[row][col]` is null for empty squares.
  final List<List<BoardCell?>> grid;

  /// Which side moves next.
  final Side currentTurn;

  /// Chronological list of all moves made so far.
  final List<MoveData> moveHistory;

  /// Pieces the player has captured from the opponent.
  final List<BoardCell> playerCaptured;

  /// Pieces the opponent has captured from the player.
  final List<BoardCell> opponentCaptured;

  /// Whether the game has ended (a King was captured).
  final bool gameOver;

  /// The winning side, if [gameOver] is true. Null if draw.
  final Side? winner;

  /// Whether the game ended in a draw (Stalemate).
  final bool isDraw;

  BoardState({
    required this.grid,
    this.currentTurn = Side.player,
    List<MoveData>? moveHistory,
    List<BoardCell>? playerCaptured,
    List<BoardCell>? opponentCaptured,
    this.gameOver = false,
    this.winner,
    this.isDraw = false,
  })  : moveHistory = moveHistory ?? [],
        playerCaptured = playerCaptured ?? [],
        opponentCaptured = opponentCaptured ?? [];

  /// Creates a fresh board with an empty 6x6 grid.
  factory BoardState.empty() {
    final grid = List.generate(
      GameConstants.boardSize,
      (_) => List<BoardCell?>.filled(GameConstants.boardSize, null),
    );
    return BoardState(grid: grid);
  }

  // ─── Query Methods ──────────────────────────────────────────────────

  /// Returns the cell at [pos], or null if empty or out of bounds.
  BoardCell? cellAt(BoardPosition pos) {
    if (!pos.isValid) return null;
    return grid[pos.row][pos.col];
  }

  /// Returns all positions containing pieces for the given [side].
  List<BoardPosition> getPiecesForSide(Side side) {
    final positions = <BoardPosition>[];
    for (int r = 0; r < GameConstants.boardSize; r++) {
      for (int c = 0; c < GameConstants.boardSize; c++) {
        final cell = grid[r][c];
        if (cell != null && cell.side == side) {
          positions.add(BoardPosition(r, c));
        }
      }
    }
    return positions;
  }

  /// Returns all legal destination squares for the piece at [position].
  ///
  /// Delegates to [MoveRules.getLegalMoves] and filters out moves that
  /// leave the own King in check.
  List<BoardPosition> getLegalMoves(BoardPosition position) {
    final cell = cellAt(position);
    if (cell == null) return const [];

    final pseudoMoves = MoveRules.getLegalMoves(this, position);
    final legalMoves = <BoardPosition>[];

    for (final dest in pseudoMoves) {
      final simulatedState = _simulateMove(position, dest);
      if (!simulatedState.isCheck(cell.side)) {
        legalMoves.add(dest);
      }
    }
    return legalMoves;
  }

  /// Fast simulation to check for check without updating full state history.
  BoardState _simulateMove(BoardPosition from, BoardPosition to) {
    final newGrid = _copyGrid();
    newGrid[to.row][to.col] = newGrid[from.row][from.col];
    newGrid[from.row][from.col] = null;
    return BoardState(grid: newGrid);
  }

  /// Checks if the King of [side] is currently under attack.
  bool isCheck(Side side) {
    final kingPos = findKing(side);
    if (kingPos == null) return false;

    final oppSide = side.opposite;
    for (final pos in getPiecesForSide(oppSide)) {
      final pseudoMoves = MoveRules.getLegalMoves(this, pos);
      if (pseudoMoves.contains(kingPos)) {
        return true;
      }
    }
    return false;
  }

  /// Checks if [side] is in Checkmate (in check and no legal moves).
  bool isCheckmate(Side side) {
    return isCheck(side) && getAllLegalMoves(side).isEmpty;
  }

  /// Checks if [side] is in Stalemate (not in check but no legal moves).
  bool isStalemate(Side side) {
    return !isCheck(side) && getAllLegalMoves(side).isEmpty;
  }

  /// Returns all legal moves for every piece belonging to [side].
  List<MoveData> getAllLegalMoves(Side side) {
    final moves = <MoveData>[];
    for (final pos in getPiecesForSide(side)) {
      final cell = cellAt(pos)!;
      for (final dest in getLegalMoves(pos)) {
        final captured = cellAt(dest);
        moves.add(MoveData(
          from: pos,
          to: dest,
          pieceType: cell.pieceType,
          side: side,
          capturedPiece: captured?.pieceType,
        ));
      }
    }
    return moves;
  }

  /// Total material value of pieces on the board for [side].
  int materialValue(Side side) {
    int value = 0;
    for (final pos in getPiecesForSide(side)) {
      value += cellAt(pos)!.pieceType.cost;
    }
    return value;
  }

  /// Finds the King's position for [side], or null if King is captured.
  BoardPosition? findKing(Side side) {
    for (final pos in getPiecesForSide(side)) {
      if (cellAt(pos)!.pieceType == PieceType.king) return pos;
    }
    return null;
  }

  // ─── Mutation Methods (return new BoardState) ───────────────────────

  /// Places a piece on the board at [pos] during the setup phase.
  ///
  /// Does not check turn order or legality — use only during placement.
  /// Returns a new [BoardState] with the piece added.
  BoardState placePiece(BoardPosition pos, BoardCell cell) {
    final newGrid = _copyGrid();
    newGrid[pos.row][pos.col] = cell;
    return BoardState(
      grid: newGrid,
      currentTurn: currentTurn,
      moveHistory: List.of(moveHistory),
      playerCaptured: List.of(playerCaptured),
      opponentCaptured: List.of(opponentCaptured),
      gameOver: gameOver,
      winner: winner,
      isDraw: isDraw,
    );
  }

  /// Executes a move and returns the resulting [BoardState].
  ///
  /// Handles captures, updates move history, captured lists,
  /// and checks for King capture (game over).
  BoardState makeMove(MoveData move) {
    final newGrid = _copyGrid();
    final movingPiece = newGrid[move.from.row][move.from.col];
    if (movingPiece == null) return this; // No piece to move.

    // Check for capture.
    final capturedCell = newGrid[move.to.row][move.to.col];
    final newPlayerCaptured = List<BoardCell>.of(playerCaptured);
    final newOpponentCaptured = List<BoardCell>.of(opponentCaptured);

    if (capturedCell != null) {
      if (move.side == Side.player) {
        newPlayerCaptured.add(capturedCell);
      } else {
        newOpponentCaptured.add(capturedCell);
      }
    }

    // Move the piece.
    newGrid[move.to.row][move.to.col] = movingPiece;
    newGrid[move.from.row][move.from.col] = null;

    // Check for King capture → game over. (Fallback just in case, but standard rules use checkmate).
    final isKingCaptured =
        capturedCell != null && capturedCell.pieceType == PieceType.king;

    final newHistory = List<MoveData>.of(moveHistory)..add(move);
    final nextTurn = isKingCaptured ? currentTurn : currentTurn.opposite;

    // Intermediate state for checkmate/stalemate calculation
    final nextState = BoardState(
      grid: newGrid,
      currentTurn: nextTurn,
      moveHistory: newHistory,
      playerCaptured: newPlayerCaptured,
      opponentCaptured: newOpponentCaptured,
      gameOver: false,
    );

    final checkmate = !isKingCaptured && nextState.isCheckmate(nextTurn);
    final stalemate = !isKingCaptured && nextState.isStalemate(nextTurn);
    final isGameOver = isKingCaptured || checkmate || stalemate;

    return BoardState(
      grid: newGrid,
      currentTurn: nextTurn,
      moveHistory: newHistory,
      playerCaptured: newPlayerCaptured,
      opponentCaptured: newOpponentCaptured,
      gameOver: isGameOver,
      winner: isKingCaptured ? move.side : (checkmate ? move.side : null),
      isDraw: stalemate,
    );
  }

  /// Deep-copies the grid so mutations don't affect the original.
  List<List<BoardCell?>> _copyGrid() {
    return List.generate(
      GameConstants.boardSize,
      (r) => List<BoardCell?>.from(grid[r]),
    );
  }
}
