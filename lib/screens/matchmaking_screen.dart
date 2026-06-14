import 'dart:async';
import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/services/save_service.dart';
import 'package:chess2/game/opponent_generator.dart';
import 'package:chess2/game/board_state.dart';
import 'package:chess2/game/board_position.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';

/// Matchmaking screen with a multi-phase animated sequence.
///
/// Phase 1 (0-1.5s): "Rakip aranıyor..." with pulsing dots, player card visible.
/// Phase 2 (1.5-2.5s): VS emblem scales in, opponent card fades in.
/// Phase 3 (2.5-3.5s): "Rakip bulundu: [Name]" text reveals.
/// Phase 4 (after 3.5s): Auto-navigate to draft, passing opponent data.
class MatchmakingScreen extends StatefulWidget {
  final Map<String, dynamic>? args;
  const MatchmakingScreen({super.key, this.args});

  @override
  State<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

enum _MatchPhase { searching, vsAppear, found, navigating }

class _MatchmakingScreenState extends State<MatchmakingScreen>
    with TickerProviderStateMixin {
  _MatchPhase _phase = _MatchPhase.searching;
  late final OpponentProfile _opponent;
  String _playerName = 'Oyuncu';
  int _playerRating = 1000;

  // Animation controllers
  late final AnimationController _pulseController;
  late final AnimationController _vsController;
  late final AnimationController _opponentFadeController;
  late final AnimationController _foundTextController;

  late final Animation<double> _pulseAnimation;
  late final Animation<double> _vsScaleAnimation;
  late final Animation<double> _opponentFadeAnimation;
  late final Animation<double> _foundTextAnimation;

  // Dots animation
  Timer? _dotsTimer;
  int _dotCount = 0;

  // Phase timers
  Timer? _phase2Timer;
  Timer? _phase3Timer;
  Timer? _phase4Timer;

  @override
  void initState() {
    super.initState();

    // Generate opponent
    _opponent = OpponentGenerator.generateProfile();

    // Load player data
    final save = SaveService.instance;
    if (save.isInitialized) {
      _playerName = save.getPlayerName();
      _playerRating = save.getRating();
    }

    // ─── Pulse animation (searching) ───
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    // ─── VS scale animation ───
    _vsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _vsScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _vsController, curve: Curves.elasticOut),
    );

    // ─── Opponent fade animation ───
    _opponentFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _opponentFadeAnimation = CurvedAnimation(
      parent: _opponentFadeController,
      curve: Curves.easeOut,
    );

    // ─── Found text animation ───
    _foundTextController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _foundTextAnimation = CurvedAnimation(
      parent: _foundTextController,
      curve: Curves.easeOut,
    );

    // ─── Dots timer ───
    _dotsTimer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (mounted) {
        setState(() => _dotCount = (_dotCount + 1) % 4);
      }
    });

    // ─── Phase transitions ───
    _phase2Timer = Timer(const Duration(milliseconds: 1500), _enterPhase2);
    _phase3Timer = Timer(const Duration(milliseconds: 2500), _enterPhase3);
    _phase4Timer = Timer(const Duration(milliseconds: 3500), _enterPhase4);
  }

  void _enterPhase2() {
    if (!mounted) return;
    setState(() => _phase = _MatchPhase.vsAppear);
    _vsController.forward();
    _opponentFadeController.forward();
  }

  void _enterPhase3() {
    if (!mounted) return;
    setState(() => _phase = _MatchPhase.found);
    _dotsTimer?.cancel();
    _foundTextController.forward();
  }

  void _enterPhase4() {
    if (!mounted) return;
    setState(() => _phase = _MatchPhase.navigating);
    
    // We are routing to Battle
    // Check if we came from Saved Deck or Placement
    var board = BoardState.empty();
    
    if (widget.args != null && widget.args!['boardState'] != null) {
      board = widget.args!['boardState'] as BoardState;
    } else if (widget.args != null && widget.args!['savedPlacement'] != null) {
      final savedPlacement = widget.args!['savedPlacement'] as Map<BoardPosition, PieceType>;
      for (final entry in savedPlacement.entries) {
        board = board.placePiece(entry.key, BoardCell(pieceType: entry.value, side: Side.player));
      }
    }
    
    board = OpponentGenerator.placeOpponentArmy(board, _opponent.army);

    Navigator.of(context).pushReplacementNamed(
      '/battle',
      arguments: {
        'boardState': board,
        'opponentName': _opponent.name,
        'opponentRating': _opponent.rating,
      },
    );
  }

  @override
  void dispose() {
    _dotsTimer?.cancel();
    _phase2Timer?.cancel();
    _phase3Timer?.cancel();
    _phase4Timer?.cancel();
    _pulseController.dispose();
    _vsController.dispose();
    _opponentFadeController.dispose();
    _foundTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
              // ─── Top bar with back ──────────────────────
              Padding(
                padding: const EdgeInsets.all(Chess2Theme.spacingL),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(Chess2Theme.radiusM),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _phase == _MatchPhase.found ||
                              _phase == _MatchPhase.navigating
                          ? 'RAKİP BULUNDU!'
                          : 'RAKİP ARANIYOR',
                      style: Chess2Theme.titleSmall.copyWith(
                        color: const Color(0xFF4E342E),
                        shadows: [const Shadow(color: Colors.white, blurRadius: 2, offset: Offset(1, 1))],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 40), // Balance
                  ],
                ),
              ),

              // ─── Main content ───────────────────────────
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Player vs Opponent cards row
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Chess2Theme.spacingXL,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Player card
                          _PlayerCard(
                            name: _playerName,
                            rating: _playerRating,
                            isPlayer: true,
                          ),

                          // VS emblem
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Chess2Theme.spacingL,
                            ),
                            child: ScaleTransition(
                              scale: _vsScaleAnimation,
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: Chess2Theme.goldButtonGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Chess2Theme.gold
                                          .withValues(alpha: 0.5),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    'VS',
                                    style: Chess2Theme.titleMedium.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: Chess2Theme.darkNavy,
                                      shadows: [],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Opponent card (fades in)
                          FadeTransition(
                            opacity: _opponentFadeAnimation,
                            child: _PlayerCard(
                              name: _opponent.name,
                              rating: _opponent.rating,
                              isPlayer: false,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: Chess2Theme.spacingXXL),

                    // Status text
                    AnimatedSwitcher(
                      duration: Chess2Theme.animNormal,
                      child: _buildStatusText(),
                    ),

                    const SizedBox(height: Chess2Theme.spacingXL),

                    // Loading indicator (shown during searching phase)
                    if (_phase == _MatchPhase.searching)
                      FadeTransition(
                        opacity: _pulseAnimation,
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Chess2Theme.gold.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ),

                    // Found checkmark
                    if (_phase == _MatchPhase.found ||
                        _phase == _MatchPhase.navigating)
                      FadeTransition(
                        opacity: _foundTextAnimation,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Chess2Theme.emerald,
                            boxShadow: [
                              BoxShadow(
                                color: Chess2Theme.emerald
                                    .withValues(alpha: 0.4),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusText() {
    switch (_phase) {
      case _MatchPhase.searching:
        final dots = '.' * _dotCount;
        return Text(
          'Rakip aranıyor$dots',
          key: ValueKey('search_$_dotCount'),
          style: Chess2Theme.titleSmall.copyWith(
            color: const Color(0xFF4E342E),
          ),
        );
      case _MatchPhase.vsAppear:
        return Text(
          'Rakip bulunuyor...',
          key: const ValueKey('connecting'),
          style: Chess2Theme.titleSmall.copyWith(
            color: const Color(0xFF4E342E),
          ),
        );
      case _MatchPhase.found:
      case _MatchPhase.navigating:
        return FadeTransition(
          opacity: _foundTextAnimation,
          child: Column(
            children: [
              Text(
                'Rakip bulundu!',
                key: const ValueKey('found'),
                style: Chess2Theme.titleSmall.copyWith(
                  color: const Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _opponent.name,
                style: Chess2Theme.titleMedium.copyWith(
                  color: const Color(0xFFB71C1C),
                ),
              ),
            ],
          ),
        );
    }
  }
}

/// A compact player/opponent identity card for the matchmaking screen.
class _PlayerCard extends StatelessWidget {
  final String name;
  final int rating;
  final bool isPlayer;

  const _PlayerCard({
    required this.name,
    required this.rating,
    required this.isPlayer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingM,
        vertical: Chess2Theme.spacingL,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5D8),
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        border: Border.all(
          color: isPlayer
              ? const Color(0xFFF57C00)
              : const Color(0xFFD32F2F),
          width: 2,
        ),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isPlayer
                  ? Chess2Theme.goldButtonGradient
                  : Chess2Theme.redButtonGradient,
              boxShadow: [
                BoxShadow(
                  color: (isPlayer ? Chess2Theme.gold : Chess2Theme.crimson)
                      .withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Center(
              child: Text(
                isPlayer ? '♔' : '♚',
                style: TextStyle(
                  fontSize: 32,
                  color: isPlayer ? Chess2Theme.darkNavy : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: Chess2Theme.spacingM),
          // Name
          Text(
            name,
            style: Chess2Theme.titleSmall.copyWith(fontSize: 14, color: const Color(0xFF4E342E)),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Rating
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events,
                size: 12,
                color: Chess2Theme.gold.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 3),
              Text(
                '$rating',
                style: Chess2Theme.goldText.copyWith(fontSize: 12, color: const Color(0xFFF57C00)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
