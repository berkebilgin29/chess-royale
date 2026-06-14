import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';

/// Renders a chess piece as a styled circular token.
///
/// Player pieces use cream/gold gradient backgrounds with dark text,
/// opponent pieces use burgundy/red gradient backgrounds with light text.
/// Supports selection glow and tap callbacks.
class PieceToken extends StatelessWidget {
  /// The type of chess piece to display.
  final PieceType pieceType;

  /// Which side owns this piece (affects color scheme).
  final Side side;

  /// Diameter of the token circle.
  final double size;

  /// Whether this token is currently selected (gold border glow).
  final bool isSelected;

  /// Callback when tapped. If null, the token is not interactive.
  final VoidCallback? onTap;

  const PieceToken({
    super.key,
    required this.pieceType,
    required this.side,
    this.size = 40,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPlayer = side == Side.player;

    // Player: silver/white gradient, dark symbol text
    // Opponent: charcoal/black gradient, light symbol text
    final bgGradient = isPlayer
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFE0E0E0), Color(0xFFBDBDBD)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF424242), Color(0xFF212121), Color(0xFF000000)],
          );

    final symbolColor = isPlayer
        ? const Color(0xFF212121) // Dark gray
        : const Color(0xFFEEEEEE); // Light gray

    final symbol = pieceType.symbol;
    final fontSize = size * 0.55;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Chess2Theme.animFast,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: bgGradient,
          border: Border.all(
            color: isSelected
                ? Chess2Theme.gold
                : (isPlayer
                    ? const Color(0xFF9E9E9E) // Gray for white pieces
                    : const Color(0xFF000000)), // Black for black pieces
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: [
            if (isSelected) ...[
              BoxShadow(
                color: Chess2Theme.gold.withValues(alpha: 0.6),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Top-left glossy highlight
            Positioned(
              top: 1,
              left: size * 0.15,
              child: Container(
                width: size * 0.4,
                height: size * 0.25,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.45),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Chess symbol
            Center(
              child: Text(
                symbol,
                style: TextStyle(
                  fontSize: fontSize,
                  color: symbolColor,
                  height: 1.1,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
