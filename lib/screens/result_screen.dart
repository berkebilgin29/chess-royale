import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_button.dart';
import 'package:chess2/widgets/chess2_panel.dart';
import 'package:chess2/widgets/piece_token.dart';
import 'package:chess2/services/save_service.dart';
import 'package:chess2/game/board_state.dart';

/// Result screen shown after a game ends.
///
/// Receives win/loss data via navigator arguments and displays
/// a celebratory or consolation view with stats and rating changes.
///
/// Expected args:
/// - 'isWin': bool
/// - 'opponentName': String
/// - 'moveCount': int
/// - 'playerCaptured': `List<BoardCell>` (pieces player captured)
/// - 'opponentCaptured': `List<BoardCell>` (pieces opponent captured)
/// - 'playerMaterial': int
/// - 'opponentMaterial': int
class ResultScreen extends StatefulWidget {
  final Map<String, dynamic> args;

  const ResultScreen({super.key, required this.args});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _popController;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _popScale;
  late Animation<double> _fadeAnim;
  late Animation<double> _pulseAnim;

  bool get _isWin => widget.args['isWin'] as bool? ?? false;
  bool get _isDraw => widget.args['isDraw'] as bool? ?? false;
  String get _opponentName => widget.args['opponentName'] as String? ?? 'Rakip';
  int get _moveCount => widget.args['moveCount'] as int? ?? 0;
  List<BoardCell> get _playerCaptured =>
      (widget.args['playerCaptured'] as List<BoardCell>?) ?? [];
  List<BoardCell> get _opponentCaptured =>
      (widget.args['opponentCaptured'] as List<BoardCell>?) ?? [];
  int get _playerMaterial => widget.args['playerMaterial'] as int? ?? 0;
  int get _opponentMaterial => widget.args['opponentMaterial'] as int? ?? 0;

  int get _ratingChange {
    if (_isDraw) return 0;
    return _isWin ? 25 : -15;
  }
  bool _statsSaved = false;

  @override
  void initState() {
    super.initState();

    // Pop-in animation for the result icon
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _popScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _popController,
        curve: Curves.elasticOut,
      ),
    );

    // Fade-in for the rest of the content
    _fadeController = AnimationController(
      vsync: this,
      duration: Chess2Theme.animSlow,
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    // Pulsing glow for the icon
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startAnimations();
    _saveStats();
  }

  void _startAnimations() async {
    _popController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();
    _pulseController.repeat(reverse: true);
  }

  void _saveStats() async {
    if (_statsSaved) return;
    _statsSaved = true;
    final save = SaveService.instance;
    if (_isDraw) {
      // No rating change, but could increment total matches played.
    } else if (_isWin) {
      await save.incrementWins();
      await save.setRating(save.getRating() + 25);
    } else {
      await save.incrementLosses();
      final newRating = (save.getRating() - 15).clamp(0, 9999);
      await save.setRating(newRating);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _isDraw
        ? const LinearGradient(colors: [Color(0xFF757575), Color(0xFF424242)])
        : (_isWin ? Chess2Theme.winGradient : Chess2Theme.loseGradient);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Chess2Theme.spacingXL),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildResultIcon(),
                  const SizedBox(height: Chess2Theme.spacingXL),
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        _buildTitle(),
                        const SizedBox(height: Chess2Theme.spacingS),
                        _buildSubtitle(),
                        const SizedBox(height: Chess2Theme.spacingXL),
                        _buildRatingChange(),
                        const SizedBox(height: Chess2Theme.spacingXL),
                        _buildStatsPanel(),
                        const SizedBox(height: Chess2Theme.spacingXXL),
                        _buildButtons(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultIcon() {
    return AnimatedBuilder(
      animation: Listenable.merge([_popScale, _pulseAnim]),
      builder: (context, child) {
        return Transform.scale(
          scale: _popScale.value,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(
                color: (_isWin ? Chess2Theme.gold : Colors.white)
                    .withValues(alpha: 0.3),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: (_isWin ? Chess2Theme.gold : Chess2Theme.crimson)
                      .withValues(alpha: _pulseAnim.value * 0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                _isDraw
                    ? Icons.handshake_rounded
                    : (_isWin ? Icons.emoji_events_rounded : Icons.shield_rounded),
                size: 60,
                color: _isDraw ? Colors.white : (_isWin ? Chess2Theme.gold : Colors.white70),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return Text(
      _isDraw ? 'BERABERE' : (_isWin ? 'KAZANDIN!' : 'KAYBETTİN!'),
      style: Chess2Theme.titleLarge.copyWith(
        fontSize: 36,
        color: _isDraw ? Colors.white : (_isWin ? Chess2Theme.gold : Colors.white),
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    final text = _isDraw
        ? 'Oynanacak legal hamle kalmadı (Pat).'
        : (_isWin
            ? 'Şah Mat! Harika oynadın.'
            : 'Şah Mat! $_opponentName seni köşeye sıkıştırdı.');
    return Text(
      text,
      style: Chess2Theme.body.copyWith(
        fontSize: 16,
        color: Colors.white.withValues(alpha: 0.8),
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildRatingChange() {
    final changeText = _ratingChange > 0 ? '+$_ratingChange' : '$_ratingChange';
    final changeColor = _isDraw ? Colors.white : (_isWin ? Chess2Theme.gold : Chess2Theme.crimson);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
        border: Border.all(
          color: changeColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.trending_up_rounded,
            color: changeColor,
            size: 22,
          ),
          const SizedBox(width: Chess2Theme.spacingS),
          Text(
            changeText,
            style: Chess2Theme.titleMedium.copyWith(
              color: changeColor,
              fontSize: 24,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'ELO',
            style: Chess2Theme.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsPanel() {
    return Chess2Panel(
      title: 'Savaş Özeti',
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.3),
          Colors.black.withValues(alpha: 0.5),
        ],
      ),
      child: Column(
        children: [
          _StatRow(
            icon: Icons.swap_vert_rounded,
            label: 'Toplam Hamle',
            value: '$_moveCount',
          ),
          _statDivider(),
          _StatRow(
            icon: Icons.diamond_rounded,
            label: 'Kalan Materyal',
            value: '$_playerMaterial',
            valueColor: Chess2Theme.gold,
          ),
          _statDivider(),
          _StatRow(
            icon: Icons.dangerous_rounded,
            label: 'Rakip Materyal',
            value: '$_opponentMaterial',
            valueColor: Chess2Theme.crimson,
          ),
          if (_playerCaptured.isNotEmpty) ...[
            _statDivider(),
            _buildCapturedRow('Ele Geçirdiklerin', _playerCaptured),
          ],
          if (_opponentCaptured.isNotEmpty) ...[
            _statDivider(),
            _buildCapturedRow('Kaybettiklerin', _opponentCaptured),
          ],
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Divider(
        color: Colors.white.withValues(alpha: 0.08),
        height: 1,
      ),
    );
  }

  Widget _buildCapturedRow(String label, List<BoardCell> pieces) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Chess2Theme.spacingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Chess2Theme.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: pieces.map((cell) {
              return PieceToken(
                pieceType: cell.pieceType,
                side: cell.side,
                size: 26,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Chess2Button(
            label: 'TEKRAR OYNA',
            icon: Icons.refresh_rounded,
            onPressed: () {
              final save = SaveService.instance;
              final savedArmy = save.getSavedArmy();
              final savedPlacement = save.getSavedPlacement();
              
              if (savedArmy != null && savedPlacement != null) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/matchmaking',
                  (route) => false,
                  arguments: {
                    'savedArmy': savedArmy,
                    'savedPlacement': savedPlacement,
                  },
                );
              } else {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/draft',
                  (route) => false,
                );
              }
            },
          ),
        ),
        const SizedBox(height: Chess2Theme.spacingM),
        SizedBox(
          width: double.infinity,
          child: Chess2Button.secondary(
            label: 'ANA MENÜ',
            icon: Icons.home_rounded,
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/main_menu',
                (route) => false,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// A single stat row in the stats panel.
class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Chess2Theme.spacingS),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: Chess2Theme.spacingM),
          Expanded(
            child: Text(label, style: Chess2Theme.body),
          ),
          Text(
            value,
            style: Chess2Theme.titleSmall.copyWith(
              color: valueColor ?? Colors.white,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}


