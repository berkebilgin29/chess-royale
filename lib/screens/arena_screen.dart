import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/services/save_service.dart';

/// The Trophy Road (Arena Progression) screen.
/// Shows arenas starting from 1000 Elo, spaced by 100 Elo each.
class ArenaScreen extends StatefulWidget {
  const ArenaScreen({super.key});

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  int _currentRating = 1000;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _currentRating = SaveService.instance.getRating();
    
    // Auto-scroll to the current arena after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentArena();
    });
  }

  void _scrollToCurrentArena() {
    final currentArenaIndex = ((_currentRating - 1000) / 100).floor().clamp(0, 50);
    // Rough estimate of item height (e.g., 200)
    final offset = currentArenaIndex * 200.0;
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A), // Dark royal blue background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Kupa Yolu', style: Chess2Theme.titleSmall),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: Chess2Theme.backgroundGradient,
        ),
        child: ListView.builder(
          controller: _scrollController,
          // Start from lowest arena at the top? 
          // Usually Trophy road has the lowest at the bottom, so let's reverse it.
          reverse: true,
          padding: const EdgeInsets.only(top: 100, bottom: 40),
          itemCount: 50, // Let's define 50 arenas
          itemBuilder: (context, index) {
            final arenaRating = 1000 + (index * 100);
            final arenaName = '${index + 1}. Arena';
            final isCurrent = _currentRating >= arenaRating && _currentRating < arenaRating + 100;
            final isReached = _currentRating >= arenaRating;

            return _buildArenaItem(arenaName, arenaRating, isCurrent, isReached);
          },
        ),
      ),
    );
  }

  Widget _buildArenaItem(String name, int requiredRating, bool isCurrent, bool isReached) {
    return Container(
      height: 200,
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The central path line connecting arenas
          Positioned(
            top: 0,
            bottom: 0,
            child: Container(
              width: 12,
              decoration: BoxDecoration(
                color: isReached ? Chess2Theme.gold : Colors.white.withValues(alpha: 0.1),
                boxShadow: isReached ? [
                  BoxShadow(
                    color: Chess2Theme.gold.withValues(alpha: 0.5),
                    blurRadius: 10,
                  )
                ] : [],
              ),
            ),
          ),
          
          // Arena Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            decoration: BoxDecoration(
              color: isReached ? const Color(0xFF1B2A4A) : Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(Chess2Theme.radiusL),
              border: Border.all(
                color: isCurrent 
                    ? Chess2Theme.gold 
                    : (isReached ? Chess2Theme.emerald : Colors.white24),
                width: isCurrent ? 3 : 1,
              ),
              boxShadow: isCurrent ? [
                BoxShadow(
                  color: Chess2Theme.gold.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ] : [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.toUpperCase(),
                  style: Chess2Theme.titleMedium.copyWith(
                    color: isReached ? Colors.white : Colors.white54,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_rounded,
                      color: isReached ? Chess2Theme.gold : Colors.white38,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$requiredRating',
                      style: Chess2Theme.subtitle.copyWith(
                        color: isReached ? Chess2Theme.gold : Colors.white54,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                if (isCurrent) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Chess2Theme.gold,
                      borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
                    ),
                    child: Text(
                      'ŞU AN BURADASIN',
                      style: Chess2Theme.caption.copyWith(
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}
