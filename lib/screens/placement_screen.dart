import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_button.dart';
import 'package:chess2/widgets/chess2_panel.dart';
import 'package:chess2/widgets/piece_token.dart';
import 'package:chess2/widgets/board_widget.dart';
import 'package:chess2/game/army.dart';
import 'package:chess2/game/board_position.dart';
import 'package:chess2/game/board_state.dart';
import 'package:chess2/game/constants.dart';
import 'package:chess2/game/opponent_generator.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/services/save_service.dart';

/// Placement screen where player positions their drafted army on the board.
///
/// Expected args:
/// - 'army': Army (player's drafted army)
/// - 'opponentName': String
/// - 'opponentRating': int
/// - 'opponentArmy': Army
class PlacementScreen extends StatefulWidget {
  final Map<String, dynamic> args;

  const PlacementScreen({super.key, required this.args});

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  bool get _isSavingOnly => widget.args['isSavingOnly'] == true;

  late Army _playerArmy;
  late String _opponentName;
  late int _opponentRating;
  late Army _opponentArmy;

  /// Tracks how many of each piece remain in the tray (not yet placed).
  late Map<PieceType, int> _trayPieces;

  /// Currently selected piece type from the tray.
  PieceType? _selectedPiece;

  /// The board state with placed pieces.
  late BoardState _boardState;

  /// Track which positions have player pieces placed.
  final Map<BoardPosition, PieceType> _placedPieces = {};

  @override
  void initState() {
    super.initState();

    _playerArmy = widget.args['army'] as Army? ?? const Army.balanced();
    _opponentName = widget.args['opponentName'] as String? ?? 'Rakip';
    _opponentRating = widget.args['opponentRating'] as int? ?? 1000;
    _opponentArmy = widget.args['opponentArmy'] as Army? ?? const Army.balanced();

    _boardState = BoardState.empty();

    // Initialize tray with King (free) + drafted pieces
    _trayPieces = {PieceType.king: 1};
    for (final entry in _playerArmy.pieces.entries) {
      if (entry.value > 0) {
        _trayPieces[entry.key] = entry.value;
      }
    }
  }

  bool get _isKingPlaced => _placedPieces.values.contains(PieceType.king);

  bool get _allPiecesPlaced =>
      _trayPieces.values.every((count) => count == 0);

  bool get _canStartBattle => _isKingPlaced && _allPiecesPlaced;

  int get _piecesRemaining {
    int total = 0;
    for (final count in _trayPieces.values) {
      total += count;
    }
    return total;
  }

  int get _piecesPlaced => _placedPieces.length;

  void _onCellTap(int row, int col) {
    final pos = BoardPosition(row, col);

    // Check if tapping a placed player piece to return to tray
    if (_placedPieces.containsKey(pos)) {
      HapticFeedback.lightImpact();
      final pieceType = _placedPieces[pos]!;
      setState(() {
        _placedPieces.remove(pos);
        _trayPieces[pieceType] = (_trayPieces[pieceType] ?? 0) + 1;
        _boardState = _rebuildBoardState();
      });
      return;
    }

    // Check if placing a selected piece
    if (_selectedPiece != null && pos.isPlayerZone) {
      if (_boardState.cellAt(pos) != null) {
        HapticFeedback.selectionClick();
        return;
      }

      final remaining = _trayPieces[_selectedPiece!] ?? 0;
      if (remaining <= 0) return;

      HapticFeedback.mediumImpact();
      setState(() {
        _placedPieces[pos] = _selectedPiece!;
        _trayPieces[_selectedPiece!] = remaining - 1;

        if (_trayPieces[_selectedPiece!] == 0) {
          _selectedPiece = _findNextAvailablePiece();
        }
        _boardState = _rebuildBoardState();
      });
    }
  }

  PieceType? _findNextAvailablePiece() {
    for (final entry in _trayPieces.entries) {
      if (entry.value > 0) return entry.key;
    }
    return null;
  }

  BoardState _rebuildBoardState() {
    var state = BoardState.empty();
    for (final entry in _placedPieces.entries) {
      state = state.placePiece(
        entry.key,
        BoardCell(pieceType: entry.value, side: Side.player),
      );
    }
    return state;
  }

  void _clearPlacements() {
    setState(() {
      for (final entry in _placedPieces.entries) {
        _trayPieces[entry.value] = (_trayPieces[entry.value] ?? 0) + 1;
      }
      _placedPieces.clear();
      _boardState = BoardState.empty();
      _selectedPiece = null;
    });
  }

  void _autoPlace() {
    _clearPlacements();
    final random = Random();

    setState(() {
      final kingCol = 2 + random.nextInt(2);
      _placedPieces[BoardPosition(5, kingCol)] = PieceType.king;
      _trayPieces[PieceType.king] = 0;

      final piecesToPlace = <PieceType>[];
      for (final entry in _playerArmy.pieces.entries) {
        for (int i = 0; i < entry.value; i++) {
          piecesToPlace.add(entry.key);
        }
      }

      final backRowPieces = <PieceType>[];
      final frontRowPieces = <PieceType>[];

      for (final piece in piecesToPlace) {
        switch (piece) {
          case PieceType.rook:
          case PieceType.queen:
          case PieceType.bishop:
            backRowPieces.add(piece);
          case PieceType.pawn:
          case PieceType.knight:
            frontRowPieces.add(piece);
          case PieceType.king:
            break;
        }
      }

      backRowPieces.shuffle(random);
      frontRowPieces.shuffle(random);

      final availableBackCols = <int>[];
      for (int c = 0; c < GameConstants.boardSize; c++) {
        if (c != kingCol) availableBackCols.add(c);
      }
      availableBackCols.shuffle(random);

      int backIdx = 0;
      final overflow = <PieceType>[];
      for (final piece in backRowPieces) {
        if (backIdx < availableBackCols.length) {
          final pos = BoardPosition(5, availableBackCols[backIdx]);
          _placedPieces[pos] = piece;
          _trayPieces[piece] = (_trayPieces[piece] ?? 1) - 1;
          backIdx++;
        } else {
          overflow.add(piece);
        }
      }

      final availableFrontCols =
          List.generate(GameConstants.boardSize, (c) => c);
      availableFrontCols.shuffle(random);

      int frontIdx = 0;
      for (final piece in frontRowPieces) {
        if (frontIdx < availableFrontCols.length) {
          final pos = BoardPosition(4, availableFrontCols[frontIdx]);
          _placedPieces[pos] = piece;
          _trayPieces[piece] = (_trayPieces[piece] ?? 1) - 1;
          frontIdx++;
        } else {
          overflow.add(piece);
        }
      }

      for (final piece in overflow) {
        bool placed = false;
        for (int r = 5; r >= 4 && !placed; r--) {
          for (int c = 0; c < GameConstants.boardSize && !placed; c++) {
            final pos = BoardPosition(r, c);
            if (!_placedPieces.containsKey(pos)) {
              _placedPieces[pos] = piece;
              _trayPieces[piece] = (_trayPieces[piece] ?? 1) - 1;
              placed = true;
            }
          }
        }
      }

      _boardState = _rebuildBoardState();
      _selectedPiece = null;
    });
  }

  void _startBattle() {
    if (!_canStartBattle) return;

    if (_isSavingOnly) {
      SaveService.instance.setSavedArmy(_playerArmy, _placedPieces);
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    Navigator.of(context).pushNamed(
      '/matchmaking',
      arguments: {
        'boardState': _boardState,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF64B5F6), Color(0xFF90CAF9), Color(0xFFFFCC80)],
          ),
        ),
        child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Chess2Theme.spacingM,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: Chess2Theme.spacingS),
                        if (!_isSavingOnly) _buildOpponentBadge(),
                        if (!_isSavingOnly) const SizedBox(height: Chess2Theme.spacingS),
                        Expanded(child: Center(child: _buildBoard())),
                        const SizedBox(height: Chess2Theme.spacingS),
                        _buildPieceTray(),
                        const SizedBox(height: Chess2Theme.spacingS),
                        _buildActionButtons(),
                        const SizedBox(height: Chess2Theme.spacingM),
                      ],
                    ),
                  ),
                ),
              ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingL,
        vertical: Chess2Theme.spacingS,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: Chess2Theme.spacingM),
          Expanded(
            child: Text('TAŞLARI DİZ',
                style: Chess2Theme.titleSmall.copyWith(
                  color: const Color(0xFF4E342E),
                  shadows: [const Shadow(color: Colors.white, blurRadius: 2, offset: Offset(1, 1))],
                ), textAlign: TextAlign.center),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _canStartBattle
                  ? Chess2Theme.emerald.withValues(alpha: 0.3)
                  : Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
            ),
            child: Text(
              '$_piecesPlaced / ${_piecesPlaced + _piecesRemaining}',
              style: Chess2Theme.bodySmall.copyWith(
                color: _canStartBattle
                    ? Chess2Theme.emeraldLight
                    : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpponentBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Chess2Theme.burgundy.withValues(alpha: 0.3),
            Chess2Theme.darkRed.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
        border: Border.all(
          color: Chess2Theme.burgundy.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.visibility_off_rounded,
              color: Colors.white54, size: 16),
          const SizedBox(width: 8),
          Text(
            'Rakip: $_opponentName  •  Rakip ordusu gizlendi',
            style: Chess2Theme.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildBoard() {
    // Build highlight map using BoardPosition keys
    final highlights = <BoardPosition, CellHighlight>{};

    for (final row in GameConstants.playerPlacementRows) {
      for (int col = 0; col < GameConstants.boardSize; col++) {
        final pos = BoardPosition(row, col);
        if (!_placedPieces.containsKey(pos)) {
          highlights[pos] = CellHighlight.placement;
        }
      }
    }

    // Build pieces map using record type (PieceType, Side)
    final pieces = <BoardPosition, (PieceType, Side)>{};
    for (final entry in _placedPieces.entries) {
      pieces[entry.key] = (entry.value, Side.player);
    }

    return BoardWidget(
      boardState: _boardState,
      pieces: pieces,
      highlightedCells: highlights,
      fogRows: const {0, 1},
      placementMode: true,
      onCellTap: _onCellTap,
    );
  }

  Widget _buildPieceTray() {
    // Build the full tray list (show all pieces including placed ones)
    final allPieceTypes = <PieceType>[PieceType.king];
    for (final type in PieceType.draftable) {
      if ((_trayPieces[type] ?? 0) > 0 ||
          _placedPieces.values.contains(type)) {
        allPieceTypes.add(type);
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5D8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7CCC8), width: 3),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(
            'Yerleştirilecek Taşlar',
            style: Chess2Theme.titleSmall.copyWith(color: const Color(0xFF4E342E)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: allPieceTypes.map((type) {
              final isSelected = _selectedPiece == type;
              final remaining = _trayPieces[type] ?? 0;
              final isAvailable = remaining > 0;

              return GestureDetector(
                onTap: isAvailable
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedPiece = isSelected ? null : type;
                        });
                      }
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  curve: Curves.easeOut,
                  transform: Matrix4.translationValues(
                      0.0, isSelected ? -6.0 : 0.0, 0.0),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFFCA28)
                        : const Color(0xFFEFEBE9),
                    borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFF57C00)
                          : const Color(0xFFD7CCC8),
                      width: isSelected ? 2 : 2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Chess2Theme.gold.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      Opacity(
                        opacity: isAvailable ? 1.0 : 0.3,
                        child: PieceToken(
                          pieceType: type,
                          side: Side.player,
                          size: 38,
                          isSelected: isSelected,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        type.displayName,
                        style: Chess2Theme.caption.copyWith(
                          color: const Color(0xFF4E342E),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: remaining > 0
                              ? const Color(0xFFFFCA28)
                              : const Color(0xFF81C784),
                          borderRadius:
                              BorderRadius.circular(Chess2Theme.radiusRound),
                          border: Border.all(
                            color: remaining > 0
                                ? const Color(0xFFF57C00)
                                : const Color(0xFF388E3C),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          remaining > 0 ? 'x$remaining' : '✓',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: remaining > 0
                                ? const Color(0xFFE65100)
                                : const Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedPiece != null) ...[
            const SizedBox(height: Chess2Theme.spacingM),
            Text(
              '${_selectedPiece!.displayName} seçildi — alt 2 sıradaki mavi alanlara dokunarak yerleştir',
              style: Chess2Theme.bodySmall.copyWith(
                color: const Color(0xFFE65100),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Chess2Button.danger(
                label: 'TEMİZLE',
                icon: Icons.clear_all_rounded,
                isSmall: true,
                onPressed:
                    _placedPieces.isNotEmpty ? _clearPlacements : null,
              ),
            ),
            const SizedBox(width: Chess2Theme.spacingM),
            Expanded(
              child: Chess2Button.secondary(
                label: 'OTOMATİK DİZ',
                icon: Icons.auto_fix_high_rounded,
                isSmall: true,
                onPressed: _autoPlace,
              ),
            ),
          ],
        ),
        const SizedBox(height: Chess2Theme.spacingM),
        SizedBox(
          width: double.infinity,
          child: Chess2Button(
            label: _isSavingOnly ? 'DESTEYİ KAYDET' : 'SAVAŞI BAŞLAT!',
            icon: _isSavingOnly ? Icons.save_rounded : Icons.local_fire_department_rounded,
            onPressed: _canStartBattle ? _startBattle : null,
          ),
        ),
        if (!_canStartBattle) ...[
          const SizedBox(height: Chess2Theme.spacingS),
          Text(
            !_isKingPlaced
                ? 'Şahını yerleştir!'
                : 'Tüm taşlarını yerleştir!',
            style: Chess2Theme.bodySmall.copyWith(
              color: Chess2Theme.goldAccent.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }
}

/// A lightweight, animated background that renders slow-moving glowing ambient orbs
/// to give a premium mobile game depth.
class _AnimatedBackground extends StatefulWidget {
  final Widget child;
  const _AnimatedBackground({required this.child});

  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = _controller.value * 2 * pi;
        final dx1 = 25.0 * sin(angle);
        final dy1 = 30.0 * cos(angle);
        final dx2 = 30.0 * cos(angle + 2.0);
        final dy2 = 25.0 * sin(angle + 1.0);

        return Stack(
          children: [
            Positioned(
              top: -80 + dy1,
              right: -40 + dx1,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFC107).withValues(alpha: 0.1),
                      const Color(0xFFFFC107).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100 + dy2,
              left: -40 + dx2,
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF1E88E5).withValues(alpha: 0.12),
                      const Color(0xFF1E88E5).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            widget.child,
          ],
        );
      },
    );
  }
}
