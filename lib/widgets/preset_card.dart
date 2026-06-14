import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/game/army.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/side.dart';
import 'package:chess2/widgets/piece_token.dart';

/// A mobile-game-style deck card displaying a preset army configuration.
///
/// Shows army name in a title ribbon, piece icon preview row,
/// cost badge, piece count badge, and a gold border highlight when selected.
class PresetCard extends StatelessWidget {
  /// The army configuration to display.
  final Army army;

  /// Whether this card is currently selected.
  final bool isSelected;

  /// Callback when the card is tapped.
  final VoidCallback? onTap;

  const PresetCard({
    super.key,
    required this.army,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Chess2Theme.animNormal,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: Chess2Theme.cardGradient,
          borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadiusLarge),
          border: Border.all(
            color: isSelected
                ? Chess2Theme.gold
                : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected ? Chess2Theme.goldGlow : Chess2Theme.cardShadow,
        ),
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(Chess2Theme.cardBorderRadiusLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Title ribbon ──
              _ArmyTitleRibbon(
                name: army.name,
                isSelected: isSelected,
              ),
              // ── Body: piece preview + badges ──
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  children: [
                    // Piece icons preview row
                    _PiecePreviewRow(army: army),
                    const SizedBox(height: Chess2Theme.spacingM),
                    // Bottom badges row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _InfoBadge(
                          icon: Icons.monetization_on_rounded,
                          value: '${army.totalCost}',
                          color: Chess2Theme.gold,
                        ),
                        const SizedBox(width: Chess2Theme.spacingM),
                        _InfoBadge(
                          icon: Icons.people_rounded,
                          value: '${army.totalPieces + 1}', // +1 for King
                          color: Chess2Theme.cream,
                        ),
                      ],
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
}

/// Title ribbon with army name and decorative gradient.
class _ArmyTitleRibbon extends StatelessWidget {
  final String name;
  final bool isSelected;

  const _ArmyTitleRibbon({
    required this.name,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isSelected
              ? [const Color(0xFF3A2A00), const Color(0xFF5D4300)]
              : [const Color(0xFF2A4A7F), const Color(0xFF1B3A6B)],
        ),
        border: Border(
          bottom: BorderSide(
            color: isSelected
                ? Chess2Theme.gold.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.shield_rounded,
            size: 18,
            color: isSelected ? Chess2Theme.gold : Chess2Theme.goldDark,
          ),
          const SizedBox(width: Chess2Theme.spacingS),
          Expanded(
            child: Text(
              name,
              style: Chess2Theme.titleSmall.copyWith(
                fontSize: 15,
                color: isSelected ? Chess2Theme.gold : Colors.white,
              ),
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: Chess2Theme.gold,
            ),
        ],
      ),
    );
  }
}

/// Horizontal row of small piece tokens showing army composition.
class _PiecePreviewRow extends StatelessWidget {
  final Army army;

  const _PiecePreviewRow({required this.army});

  @override
  Widget build(BuildContext context) {
    final pieces = <Widget>[];

    // Always show King first
    pieces.add(
      PieceToken(
        pieceType: PieceType.king,
        side: Side.player,
        size: 30,
      ),
    );

    // Then each drafted piece type
    for (final type in PieceType.draftable) {
      final count = army.countOf(type);
      for (int i = 0; i < count && pieces.length < 12; i++) {
        pieces.add(
          PieceToken(
            pieceType: type,
            side: Side.player,
            size: 26,
          ),
        );
      }
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: pieces,
    );
  }
}

/// A small pill badge with icon and value.
class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _InfoBadge({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
