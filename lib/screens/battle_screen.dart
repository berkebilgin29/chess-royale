import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/piece_token.dart';
import 'package:chess2/widgets/board_widget.dart';
import 'package:chess2/widgets/player_card.dart';
import 'package:chess2/game/board_position.dart';
import 'package:chess2/game/board_state.dart';
import 'package:chess2/game/bot_ai.dart';
import 'package:chess2/game/move_data.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/services/save_service.dart';

/// The main battle screen where the chess game plays out.
///
/// Expected args:
/// - 'boardState': BoardState (fully placed with both armies)
/// - 'opponentName': String
/// - 'opponentRating': int
class BattleScreen extends StatefulWidget {
  final Map<String, dynamic> args;

  const BattleScreen({super.key, required this.args});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with TickerProviderStateMixin {
  late BoardState _boardState;
  late String _opponentName;
  late int _opponentRating;

  BoardPosition? _selectedPosition;
  List<BoardPosition> _legalMoves = [];
  bool _isOpponentThinking = false;
  bool _gameOver = false;
  MoveData? _lastMove;

  late AnimationController _turnPulseController;
  late AnimationController _revealController;
  late Animation<double> _revealAnim;

  @override
  void initState() {
    super.initState();

    _boardState = widget.args['boardState'] as BoardState? ?? BoardState.empty();
    _opponentName = widget.args['opponentName'] as String? ?? 'Rakip';
    _opponentRating = widget.args['opponentRating'] as int? ?? 1000;

    _turnPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _revealAnim = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOut,
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _revealController.forward();
    });
  }

  @override
  void dispose() {
    _turnPulseController.dispose();
    _revealController.dispose();
    super.dispose();
  }

  bool get _isPlayerTurn =>
      _boardState.currentTurn == Side.player && !_isOpponentThinking;

  void _onCellTap(int row, int col) {
    if (_gameOver || !_isPlayerTurn) return;

    final pos = BoardPosition(row, col);
    final cell = _boardState.cellAt(pos);

    // If tapping on a legal move destination, execute the move
    if (_selectedPosition != null && _legalMoves.contains(pos)) {
      _executePlayerMove(pos);
      return;
    }

    // If tapping on own piece, select it
    if (cell != null && cell.side == Side.player) {
      HapticFeedback.lightImpact();
      final moves = _boardState.getLegalMoves(pos);
      setState(() {
        _selectedPosition = pos;
        _legalMoves = moves;
      });
      return;
    }

    // Otherwise deselect
    setState(() {
      _selectedPosition = null;
      _legalMoves = [];
    });
  }

  void _executePlayerMove(BoardPosition destination) {
    final cell = _boardState.cellAt(_selectedPosition!);
    if (cell == null) return;

    final captured = _boardState.cellAt(destination);
    
    if (captured != null) {
      if (captured.pieceType == PieceType.king) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    } else {
      HapticFeedback.selectionClick();
    }

    final move = MoveData(
      from: _selectedPosition!,
      to: destination,
      pieceType: cell.pieceType,
      side: Side.player,
      capturedPiece: captured?.pieceType,
    );

    setState(() {
      _boardState = _boardState.makeMove(move);
      _lastMove = move;
      _selectedPosition = null;
      _legalMoves = [];
    });

    if (_boardState.gameOver) {
      _handleGameOver();
      return;
    }

    _startOpponentTurn();
  }

  void _startOpponentTurn() {
    setState(() => _isOpponentThinking = true);

    final thinkTime = 800 + Random().nextInt(700);
    Timer(Duration(milliseconds: thinkTime), () {
      if (!mounted) return;

      final botMove = BotAI.getBestMove(_boardState);
      if (botMove == null) {
        _navigateToResult(true);
        return;
      }

      final captured = _boardState.cellAt(botMove.to);
      if (captured != null) {
        if (captured.pieceType == PieceType.king) {
          HapticFeedback.heavyImpact();
        } else {
          HapticFeedback.mediumImpact();
        }
      } else {
        HapticFeedback.selectionClick();
      }

      setState(() {
        _boardState = _boardState.makeMove(botMove);
        _lastMove = botMove;
        _isOpponentThinking = false;
      });

      if (_boardState.gameOver) {
        _handleGameOver();
      }
    });
  }

  void _handleGameOver() {
    HapticFeedback.heavyImpact();
    setState(() => _gameOver = true);
    final isWin = _boardState.winner == Side.player;

    Timer(const Duration(milliseconds: 800), () {
      if (mounted) _navigateToResult(isWin);
    });
  }

  void _navigateToResult(bool isWin) {

    Navigator.of(context).pushReplacementNamed(
      '/result',
      arguments: {
        'isWin': isWin,
        'isDraw': _boardState.isDraw,
        'opponentName': _opponentName,
        'moveCount': _boardState.moveHistory.length,
        'playerCaptured': _boardState.playerCaptured,
        'opponentCaptured': _boardState.opponentCaptured,
        'playerMaterial': _boardState.materialValue(Side.player),
        'opponentMaterial': _boardState.materialValue(Side.opponent),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: Chess2Theme.backgroundGradient,
        ),
        child: _AnimatedBackground(
          child: SafeArea(
            child: Column(
              children: [
                _buildOpponentBar(),
                _buildTurnIndicator(),
                Expanded(child: _buildBoardArea()),
                _buildPlayerBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOpponentBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: PlayerCard(
        name: _opponentName,
        rating: _opponentRating,
        materialValue: _boardState.materialValue(Side.opponent),
        capturedPieces: _boardState.opponentCaptured
            .map((c) => c.pieceType)
            .toList(),
        isPlayer: false,
      ),
    );
  }

  Widget _buildPlayerBar() {
    final save = SaveService.instance;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: PlayerCard(
        name: save.getPlayerName(),
        rating: save.getRating(),
        materialValue: _boardState.materialValue(Side.player),
        capturedPieces: _boardState.playerCaptured
            .map((c) => c.pieceType)
            .toList(),
        isPlayer: true,
      ),
    );
  }

  Widget _buildTurnIndicator() {
    final String text;
    final LinearGradient gradient;
    final Color textColor;
    final Color borderColor;

    final isCheck = !_gameOver && _isPlayerTurn && _boardState.isCheck(Side.player);

    if (_gameOver) {
      if (_boardState.isDraw) {
        text = 'BERABERE (PAT)';
        gradient = const LinearGradient(colors: [Color(0xFF9E9E9E), Color(0xFF757575)]);
        textColor = Colors.white;
        borderColor = Colors.white54;
      } else {
        final isWin = _boardState.winner == Side.player;
        text = isWin ? 'KAZANDIN! (MAT)' : 'KAYBETTİN! (MAT)';
        gradient = isWin ? Chess2Theme.goldButtonGradient : Chess2Theme.redButtonGradient;
        textColor = isWin ? Chess2Theme.darkNavy : Colors.white;
        borderColor = isWin ? Chess2Theme.goldLight : Colors.white.withValues(alpha: 0.3);
      }
    } else if (_isOpponentThinking) {
      text = '$_opponentName DÜŞÜNÜYOR...';
      gradient = Chess2Theme.redButtonGradient;
      textColor = Colors.white;
      borderColor = const Color(0xFFEF5350).withValues(alpha: 0.5);
    } else if (isCheck) {
      text = '⚠️ ŞAH ÇEKİLDİ ⚠️';
      gradient = const LinearGradient(colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)]);
      textColor = Colors.white;
      borderColor = const Color(0xFFFF5252);
    } else {
      text = 'SIRA SENDE';
      gradient = Chess2Theme.goldButtonGradient;
      textColor = Chess2Theme.darkNavy;
      borderColor = Chess2Theme.goldLight;
    }

    return AnimatedBuilder(
      animation: _turnPulseController,
      builder: (context, child) {
        final scale = 1.0 + (_turnPulseController.value * 0.04);
        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: (gradient.colors.first).withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isOpponentThinking) ...[
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  text,
                  style: Chess2Theme.buttonTextSmall.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
                  ),
                  child: Text(
                    'Hamle: ${_boardState.moveHistory.length}',
                    style: GoogleFonts.fredoka(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBoardArea() {
    // Build highlights using BoardPosition keys
    final highlights = <BoardPosition, CellHighlight>{};

    if (_selectedPosition != null) {
      highlights[_selectedPosition!] = CellHighlight.selected;
    }

    for (final move in _legalMoves) {
      final cell = _boardState.cellAt(move);
      if (cell != null && cell.side != Side.player) {
        highlights[move] = CellHighlight.capture;
      } else {
        highlights[move] = CellHighlight.legalMove;
      }
    }

    if (_lastMove != null) {
      highlights.putIfAbsent(_lastMove!.from, () => CellHighlight.lastMove);
      highlights.putIfAbsent(_lastMove!.to, () => CellHighlight.lastMove);
    }

    // Build pieces map using record type
    final pieces = <BoardPosition, (PieceType, Side)>{};
    for (int r = 0; r < 6; r++) {
      for (int c = 0; c < 6; c++) {
        final pos = BoardPosition(r, c);
        final cell = _boardState.cellAt(pos);
        if (cell != null) {
          pieces[pos] = (cell.pieceType, cell.side);
        }
      }
    }

    return FadeTransition(
      opacity: _revealAnim,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: BoardWidget(
                boardState: _boardState,
                pieces: pieces,
                highlightedCells: highlights,
                onCellTap: _onCellTap,
                placementMode: false,
              ),
            ),
            const SizedBox(height: Chess2Theme.spacingS),
            if (_selectedPosition != null)
              _buildSelectedPieceInfo()
            else
              Text(
                _isPlayerTurn ? 'Taş seçerek legal hamleleri gör' : '',
                style: Chess2Theme.bodySmall
                    .copyWith(color: Colors.white38),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedPieceInfo() {
    final cell = _boardState.cellAt(_selectedPosition!);
    if (cell == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Chess2Theme.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
        border: Border.all(color: Chess2Theme.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PieceToken(
            pieceType: cell.pieceType,
            side: cell.side,
            size: 24,
          ),
          const SizedBox(width: 8),
          Text(
            '${cell.pieceType.displayName} seçildi',
            style: Chess2Theme.bodySmall.copyWith(
              color: Chess2Theme.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_legalMoves.length} hamle',
            style: Chess2Theme.caption.copyWith(color: Colors.white54),
          ),
        ],
      ),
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
        final dx1 = 20.0 * sin(angle);
        final dy1 = 25.0 * cos(angle);
        final dx2 = 25.0 * cos(angle + 2.0);
        final dy2 = 20.0 * sin(angle + 1.0);

        return Stack(
          children: [
            Positioned(
              top: -60 + dy1,
              left: -40 + dx1,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFC107).withValues(alpha: 0.08),
                      const Color(0xFFFFC107).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -60 + dy2,
              right: -40 + dx2,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF1E88E5).withValues(alpha: 0.1),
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
