import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/services/save_service.dart';
import 'package:chess2/widgets/chess2_logo.dart';
import 'package:chess2/game/army.dart';
import 'package:chess2/game/board_position.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/board_state.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/game/opponent_generator.dart';

/// Main menu screen overhauled to feature a Stitch V1 / Clash Royale-style UI.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // Floating animation for arena island
  late final AnimationController _floatingController;
  late final Animation<double> _floatingAnimation;

  // Pulse animation for the primary play button
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  String _playerName = 'Oyuncu';
  int _rating = 1000;
  int _gold = 1000;
  int _gems = 100;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _floatingAnimation = Tween<double>(begin: -8.0, end: 8.0).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadPlayerData();
    _fadeController.forward();
  }

  void _loadPlayerData() {
    final save = SaveService.instance;
    if (save.isInitialized) {
      setState(() {
        _playerName = save.getPlayerName();
        _rating = save.getRating();
        _gold = save.getGold();
        _gems = save.getGems();
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _floatingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onBattlePressed() {
    final save = SaveService.instance;
    final savedArmy = save.getSavedArmy();
    final savedPlacement = save.getSavedPlacement();

    if (savedArmy == null || savedPlacement == null) {
      // If no saved deck, go straight to draft
      Navigator.of(context).pushNamed('/draft');
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Chess2Theme.deepNavy,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Savaşa Gir', style: Chess2Theme.titleSmall.copyWith(fontSize: 20)),
          content: Text(
            'Kayıtlı destenle mi oynamak istersin, yoksa sıfırdan yeni deste mi kurmak istersin?',
            style: Chess2Theme.body.copyWith(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/draft');
              },
              child: Text('YENİ KUR', style: TextStyle(color: Chess2Theme.gold.withValues(alpha: 0.8), fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Chess2Theme.emerald,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                _startBattleWithSaved(savedArmy, savedPlacement);
              },
              child: const Text('KAYITLI DESTE', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _startBattleWithSaved(Army savedArmy, Map<BoardPosition, PieceType> savedPlacement) {
    Navigator.of(context).pushNamed(
      '/matchmaking',
      arguments: {
        'savedArmy': savedArmy,
        'savedPlacement': savedPlacement,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/backgrounds/premium_arena_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                _buildTopResourceBar(),
                const SizedBox(height: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),
                      _buildCenterLogoArea(),
                      const Spacer(),
                      _buildTrophyProgress(),
                    ],
                  ),
                ),
                _buildBottomNavigationBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopResourceBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Parchment Panel
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 48, 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E5D8), // Light parchment
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD7CCC8), width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _playerName.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF4E342E),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFFFFCA28), size: 18),
                    const SizedBox(width: 4),
                    Text('$_rating', style: const TextStyle(color: Color(0xFF8D6E63), fontSize: 15, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD7CCC8),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: ((_rating - 1000) % 100) / 100.0, // ELO progress
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFCA28),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Gold & Gems
                Row(
                  children: [
                    _buildResourcePill(Icons.monetization_on, _gold, const Color(0xFFFFD54F), const Color(0xFFFFF8E1), const Color(0xFFFF8F00)),
                    const SizedBox(width: 12),
                    _buildResourcePill(Icons.diamond, _gems, const Color(0xFF81C784), const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
                  ],
                ),
              ],
            ),
          ),
          
          // Blue Level Hexagon Badge
          Positioned(
            top: -15,
            right: -15,
            child: _buildHexagonBadge(5),
          ),
        ],
      ),
    );
  }

  Widget _buildHexagonBadge(int level) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF29B6F6),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF0288D1), width: 4),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 4))],
      ),
      child: Center(
        child: Text(
          level.toString(),
          style: const TextStyle(
            color: Colors.white, 
            fontSize: 32, 
            fontWeight: FontWeight.w900, 
            shadows: [Shadow(color: Colors.black54, blurRadius: 2, offset: Offset(2, 2))]
          ),
        ),
      ),
    );
  }

  Widget _buildResourcePill(IconData icon, int amount, Color bgColor, Color fgColor, Color borderColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: borderColor, size: 18),
          const SizedBox(width: 6),
          Text(
            amount.toString(),
            style: TextStyle(color: borderColor, fontWeight: FontWeight.w900, fontSize: 14),
          ),
          const SizedBox(width: 8),
          Icon(Icons.add_circle, color: borderColor, size: 18),
        ],
      ),
    );
  }

  Widget _buildCenterLogoArea() {
    final arenaIndex = ((_rating - 1000) / 100).floor().clamp(0, 50);
    final arenaName = 'Arena ${arenaIndex + 1}';
    
    return Center(
      child: AnimatedBuilder(
        animation: _floatingAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _floatingAnimation.value),
            child: child,
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed('/arena'),
              child: Column(
                children: [
                  const Chess2Logo(size: 160),
                  const SizedBox(height: 12),
                  Text(
                    arenaName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(0, 4))],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _onBattlePressed,
              child: ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFEE58), Color(0xFFFFB300)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 5)),
                    ],
                  ),
                  child: const Text(
                    'BATTLE',
                    style: TextStyle(
                      color: Color(0xFFE65100), // Deep orange
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      shadows: [Shadow(color: Colors.white, blurRadius: 2, offset: Offset(1, 1))],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrophyProgress() {
    final arenaIndex = ((_rating - 1000) / 100).floor().clamp(0, 50);
    final currentArenaBaseRating = 1000 + (arenaIndex * 100);
    final progress = (_rating - currentArenaBaseRating) / 100.0;

    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTrophyIcon(Icons.emoji_events, true),
              const SizedBox(width: 80),
              _buildTrophyIcon(Icons.emoji_events, false),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: 300,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF5C6BC0), // Light indigo
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF3F51B5), width: 3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFCA28), // Yellow progress
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrophyIcon(IconData icon, bool active) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE3F2FD) : const Color(0xFF9FA8DA),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Icon(icon, color: active ? const Color(0xFFFFCA28) : Colors.white70, size: 28),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 8, top: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF7E57C2), // Purple theme
        border: Border(top: BorderSide(color: Color(0xFF512DA8), width: 3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildBottomNavTab(Icons.inventory_2, 'Shop', null),
          _buildBottomNavTab(Icons.style, 'Cards', () => Navigator.of(context).pushNamed('/draft', arguments: {'isSavingOnly': true})),
          _buildBottomNavTab(Icons.home_filled, 'Battle', null, isActive: true),
          _buildBottomNavTab(Icons.people, 'Social', null),
          _buildBottomNavTab(Icons.emoji_events, 'Events', () => Navigator.of(context).pushNamed('/arena')),
        ],
      ),
    );
  }

  Widget _buildBottomNavTab(IconData icon, String label, VoidCallback? onTap, {bool isActive = false}) {
    final color = isActive ? Colors.white : const Color(0xFFB39DDB);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: isActive ? 30 : 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
