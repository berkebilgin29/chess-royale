import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/game/board_position.dart';
import 'package:chess2/game/board_state.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/widgets/piece_token.dart';

/// The type of cell highlight on the board.
enum CellHighlight {
  /// No highlight.
  none,

  /// The cell is the currently selected piece.
  selected,

  /// The cell is a legal move destination.
  legalMove,

  /// The cell is a legal capture destination.
  capture,

  /// The cell is in the placement zone.
  placement,

  /// The cell was part of the last move.
  lastMove,
}

/// A 6×6 chess board widget built with Flutter containers.
///
/// Renders the board frame, tiles, piece tokens, highlights, and fog of war.
/// Used in both the placement screen and battle screen.
class BoardWidget extends StatelessWidget {
  /// Current board state. If null, renders an empty board.
  final BoardState? boardState;

  /// Map of cell positions to their highlight type.
  final Map<BoardPosition, CellHighlight> highlightedCells;

  /// The currently selected cell (if any).
  final BoardPosition? selectedCell;

  /// Callback when a cell is tapped, providing row and column.
  final void Function(int row, int col)? onCellTap;

  /// Whether the board is in placement mode (shows placement zone).
  final bool placementMode;

  /// Set of row indices that are covered by fog of war.
  final Set<int> fogRows;

  /// Externally-provided pieces map (for placement screen before a full
  /// BoardState exists). Maps position → (PieceType, Side).
  final Map<BoardPosition, (PieceType, Side)>? pieces;

  const BoardWidget({
    super.key,
    this.boardState,
    this.highlightedCells = const {},
    this.selectedCell,
    this.onCellTap,
    this.placementMode = false,
    this.fogRows = const {},
    this.pieces,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate cell size to fit within available width and height
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        final totalFrameWidth = Chess2Theme.boardFrameWidth * 2;
        final totalPadding = Chess2Theme.boardPadding * 2;
        final availableForCellsWidth = maxWidth - totalFrameWidth - totalPadding;
        
        double cellSize = (availableForCellsWidth / 6).floorToDouble();
        
        // If height constraint is finite, also make sure board fits vertically
        if (maxHeight.isFinite) {
          // Subtract a safety margin (50px) for status/selected piece text below board
          final availableForCellsHeight = maxHeight - totalFrameWidth - totalPadding - 50;
          if (availableForCellsHeight > 0) {
            final cellSizeHeight = (availableForCellsHeight / 6).floorToDouble();
            if (cellSizeHeight < cellSize) {
              cellSize = cellSizeHeight;
            }
          }
        }
        
        // Ensure cellSize does not shrink below a minimum playable size
        if (cellSize < 24.0) {
          cellSize = 24.0;
        }

        final boardSize = cellSize * 6;

        return Center(
          child: Container(
            width: boardSize + totalFrameWidth + totalPadding,
            decoration: BoxDecoration(
              // Outer gold frame
              borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFE054),
                  Color(0xFFFFB300),
                  Color(0xFFE08B00),
                ],
              ),
              boxShadow: Chess2Theme.heavyShadow,
            ),
            padding: EdgeInsets.all(Chess2Theme.boardFrameWidth),
            child: Container(
              decoration: BoxDecoration(
                color: Chess2Theme.boardFrame,
                borderRadius: BorderRadius.circular(Chess2Theme.radiusS),
              ),
              padding: EdgeInsets.all(Chess2Theme.boardPadding),
              child: SizedBox(
                width: boardSize,
                height: boardSize,
                child: Column(
                  children: List.generate(6, (row) {
                    return Row(
                      children: List.generate(6, (col) {
                        return _BoardCell(
                          row: row,
                          col: col,
                          cellSize: cellSize,
                          highlight: _getHighlight(row, col),
                          isSelected: selectedCell != null &&
                              selectedCell!.row == row &&
                              selectedCell!.col == col,
                          pieceInfo: _getPieceAt(row, col),
                          isFogged: fogRows.contains(row),
                          isPlacementZone: placementMode &&
                              (row == 4 || row == 5),
                          onTap: onCellTap != null
                              ? () => onCellTap!(row, col)
                              : null,
                        );
                      }),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  CellHighlight _getHighlight(int row, int col) {
    final pos = BoardPosition(row, col);
    return highlightedCells[pos] ?? CellHighlight.none;
  }

  /// Returns (PieceType, Side) at the given position from either
  /// the boardState or the external pieces map.
  (PieceType, Side)? _getPieceAt(int row, int col) {
    final pos = BoardPosition(row, col);

    // Check external pieces map first (for placement screen)
    if (pieces != null && pieces!.containsKey(pos)) {
      return pieces![pos];
    }

    // Then check boardState
    if (boardState != null) {
      final cell = boardState!.cellAt(pos);
      if (cell != null) {
        return (cell.pieceType, cell.side);
      }
    }

    return null;
  }
}

/// A single cell on the board.
class _BoardCell extends StatelessWidget {
  final int row;
  final int col;
  final double cellSize;
  final CellHighlight highlight;
  final bool isSelected;
  final (PieceType, Side)? pieceInfo;
  final bool isFogged;
  final bool isPlacementZone;
  final VoidCallback? onTap;

  const _BoardCell({
    required this.row,
    required this.col,
    required this.cellSize,
    required this.highlight,
    required this.isSelected,
    required this.pieceInfo,
    required this.isFogged,
    required this.isPlacementZone,
    this.onTap,
  });

  bool get _isLightTile => (row + col) % 2 == 0;

  @override
  Widget build(BuildContext context) {
    final baseColor =
        _isLightTile ? Chess2Theme.boardLight : Chess2Theme.boardDark;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: cellSize,
        height: cellSize,
        child: Stack(
          children: [
            // ── Base tile ──
            Container(
              decoration: BoxDecoration(
                color: baseColor,
                // Beveled gradient for both light and dark tiles to look like physical plastic/wood
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    baseColor.withValues(alpha: 1.0),
                    baseColor.withValues(alpha: 0.82),
                  ],
                ),
                // Crisp physical grid borders
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.16),
                  width: 1.0,
                ),
              ),
            ),

            // ── Placement zone tint ──
            if (isPlacementZone && highlight == CellHighlight.none)
              Container(
                color: Chess2Theme.highlightPlacement,
              ),

            // ── Highlight overlays ──
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              color: _getHighlightColor(),
            ),

            // ── Selected cell ──
            if (isSelected)
              Container(
                decoration: BoxDecoration(
                  color: Chess2Theme.highlightSelected,
                  border: Border.all(
                    color: Chess2Theme.gold,
                    width: 2,
                  ),
                ),
              ),

            // ── Piece token ──
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: pieceInfo != null && !isFogged
                  ? Center(
                      key: ValueKey('${pieceInfo!.$1.name}_${pieceInfo!.$2.name}'),
                      child: PieceToken(
                        pieceType: pieceInfo!.$1,
                        side: pieceInfo!.$2,
                        size: cellSize * 0.78,
                        isSelected: isSelected,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),

            // ── Legal move dot (when no piece) ──
            if (highlight == CellHighlight.legalMove && pieceInfo == null)
              Center(
                child: Container(
                  width: cellSize * 0.28,
                  height: cellSize * 0.28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Chess2Theme.highlightMove.withValues(alpha: 0.7),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.3),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),

            // ── Capture corners (when there's a piece to capture) ──
            if (highlight == CellHighlight.capture)
              CustomPaint(
                size: Size(cellSize, cellSize),
                painter: _CaptureCornersPainter(
                  color: Chess2Theme.highlightAttack,
                ),
              ),

            // ── Fog of war overlay ──
            if (isFogged)
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0C1424),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _StripesPainter(),
                      ),
                    ),
                    Center(
                      child: Icon(
                        Icons.lock_rounded,
                        size: cellSize * 0.35,
                        color: Chess2Theme.gold.withValues(alpha: 0.25),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getHighlightColor() {
    switch (highlight) {
      case CellHighlight.legalMove:
        return Chess2Theme.highlightMove;
      case CellHighlight.capture:
        return Chess2Theme.highlightAttack;
      case CellHighlight.placement:
        return Chess2Theme.highlightPlacement;
      case CellHighlight.lastMove:
        return Chess2Theme.highlightLastMove;
      case CellHighlight.selected:
        return Chess2Theme.highlightSelected;
      case CellHighlight.none:
        return Colors.transparent;
    }
  }
}

/// Paints red triangular corners to indicate a capture-able cell.
class _CaptureCornersPainter extends CustomPainter {
  final Color color;

  _CaptureCornersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cornerSize = size.width * 0.22;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(cornerSize, 0)
        ..lineTo(0, cornerSize)
        ..close(),
      paint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width, 0)
        ..lineTo(size.width - cornerSize, 0)
        ..lineTo(size.width, cornerSize)
        ..close(),
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height)
        ..lineTo(cornerSize, size.height)
        ..lineTo(0, size.height - cornerSize)
        ..close(),
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width, size.height)
        ..lineTo(size.width - cornerSize, size.height)
        ..lineTo(size.width, size.height - cornerSize)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CaptureCornersPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Paints diagonal stripes for a fog-of-war effect.
class _StripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const step = 12.0;
    for (double i = -size.height; i < size.width; i += step) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
