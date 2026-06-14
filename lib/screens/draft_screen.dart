import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_button.dart';
import 'package:chess2/widgets/chess2_panel.dart';
import 'package:chess2/game/army.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/constants.dart';

/// Army drafting screen where the player picks pieces within a 20-point budget.
///
/// Can be entered standalone (from main menu "ORDULAR") or from matchmaking
/// (with opponent data passed via [args]).
class DraftScreen extends StatefulWidget {
  /// Optional navigation arguments from matchmaking.
  /// Expected keys: 'opponentName', 'opponentRating', 'opponentArmy', 'fromMatchmaking'.
  final Map<String, dynamic>? args;

  const DraftScreen({super.key, this.args});

  @override
  State<DraftScreen> createState() => _DraftScreenState();
}

class _DraftScreenState extends State<DraftScreen>
    with SingleTickerProviderStateMixin {
  late Army _army;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  bool get _fromMatchmaking =>
      widget.args != null && widget.args!['fromMatchmaking'] == true;

  @override
  void initState() {
    super.initState();
    _army = Army.empty();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  int get _budget => _army.totalCost;
  int get _pieceCount => _army.totalPieces;
  bool get _isReady =>
      _budget == GameConstants.totalBudget &&
      _pieceCount <= GameConstants.maxNonKingPieces;

  void _addPiece(PieceType type) {
    final current = _army.countOf(type);
    if (current >= type.maxCount) return;
    if (_budget + type.cost > GameConstants.totalBudget) return;
    if (_pieceCount + 1 > GameConstants.maxNonKingPieces) return;
    setState(() => _army = _army.addPiece(type));
  }

  void _removePiece(PieceType type) {
    if (_army.countOf(type) <= 0) return;
    setState(() => _army = _army.removePiece(type));
  }

  void _selectPreset(Army preset) {
    setState(() => _army = preset.copyWith());
  }

  void _navigateToPlacement() {
    if (!_isReady) return;
    final args = <String, dynamic>{
      'army': _army,
      ...?widget.args,
    };
    if (_fromMatchmaking) {
      Navigator.of(context).pushReplacementNamed('/placement', arguments: args);
    } else {
      Navigator.of(context).pushNamed('/placement', arguments: args);
    }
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
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  // ─── Top bar ──────────────────────────────
                  _buildTopBar(),

                  // ─── Budget bar ───────────────────────────
                  _buildBudgetBar(),

                  // ─── Helper text ──────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Chess2Theme.spacingXL,
                      vertical: Chess2Theme.spacingS,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isReady
                            ? Chess2Theme.emerald.withValues(alpha: 0.15)
                            : Colors.black.withValues(alpha: 0.2),
                        borderRadius:
                            BorderRadius.circular(Chess2Theme.radiusRound),
                        border: Border.all(
                          color: _isReady
                              ? Chess2Theme.emeraldLight.withValues(alpha: 0.3)
                              : Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Text(
                        _isReady
                            ? 'HAZIR! SAVAŞA GİDEBİLİRSİN 🎉'
                            : 'Şah eklendi (Bedava). Tam 20 puan harca!',
                        style: _isReady
                            ? Chess2Theme.titleSmall.copyWith(
                                color: Chess2Theme.emeraldLight,
                                fontSize: 13,
                              )
                            : Chess2Theme.subtitle.copyWith(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                  // ─── Preset armies ────────────────────────
                  _buildPresetRow(),

                  // ─── Piece cards ──────────────────────────
                  Expanded(
                    child: _buildPieceList(),
                  ),

                  // ─── Bottom CTA ───────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: Chess2Button(
                      label: 'DİZİLİŞE GEÇ',
                      icon: Icons.grid_on_rounded,
                      onPressed: _isReady ? _navigateToPlacement : null,
                      enabled: _isReady,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }

  // ─── Top Bar ────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingL,
        vertical: Chess2Theme.spacingM,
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
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: Chess2Theme.spacingM),
          Expanded(
            child: Text(
              'ORDUNU KUR',
              style: Chess2Theme.titleMedium.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF4E342E),
                shadows: [const Shadow(color: Colors.white, blurRadius: 2, offset: Offset(1, 1))],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 40), // Balance
        ],
      ),
    );
  }

  // ─── Budget Bar ─────────────────────────────────────────

  Widget _buildBudgetBar() {
    final budgetFraction = _budget / GameConstants.totalBudget;
    final isOver = _budget > GameConstants.totalBudget;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Chess2Theme.spacingXL),
      child: Container(
        padding: const EdgeInsets.all(Chess2Theme.cardPadding),
        decoration: BoxDecoration(
          color: const Color(0xFFF3E5D8), // Light parchment
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD7CCC8), width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Budget label
                Row(
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      color: isOver ? Chess2Theme.crimson : Chess2Theme.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Bütçe: $_budget / ${GameConstants.totalBudget}',
                      style: Chess2Theme.titleSmall.copyWith(
                        fontSize: 15,
                        color: isOver
                            ? Chess2Theme.crimson
                            : _isReady
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFF57F17),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                // Piece count
                Row(
                  children: [
                    const Icon(
                      Icons.people_alt_rounded,
                      color: Color(0xFF5D4037),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Taş: ${_pieceCount + 1} / ${GameConstants.maxNonKingPieces + 1}',
                      style: Chess2Theme.body.copyWith(
                        color: const Color(0xFF4E342E),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Chess2Theme.spacingM),
            // Glossy health-bar style progress bar
            Container(
              height: 16,
              decoration: BoxDecoration(
                color: Chess2Theme.deepNavy,
                borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
                child: Stack(
                  children: [
                    AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 300),
                      widthFactor: budgetFraction.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _isReady
                                ? [
                                    Chess2Theme.emeraldLight,
                                    Chess2Theme.emerald,
                                  ]
                                : isOver
                                    ? [
                                        Chess2Theme.crimson,
                                        Chess2Theme.darkRed,
                                      ]
                                    : [
                                        Chess2Theme.goldLight,
                                        Chess2Theme.gold,
                                      ],
                          ),
                        ),
                      ),
                    ),
                    // Glossy shine top overlay
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.25),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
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

  // ─── Preset Row ─────────────────────────────────────────

  Widget _buildPresetRow() {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: Chess2Theme.spacingXL,
          vertical: Chess2Theme.spacingM,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: GameConstants.presetArmies.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: Chess2Theme.spacingM),
        itemBuilder: (context, index) {
          final preset = GameConstants.presetArmies[index];
          final isSelected = _army.totalCost == preset.totalCost &&
              _army.totalPieces == preset.totalPieces &&
              _armyMatchesPreset(preset);

          return _PresetCard(
            army: preset,
            isSelected: isSelected,
            onTap: () => _selectPreset(preset),
          );
        },
      ),
    );
  }

  bool _armyMatchesPreset(Army preset) {
    for (final type in PieceType.draftable) {
      if (_army.countOf(type) != preset.countOf(type)) return false;
    }
    return true;
  }

  // ─── Piece List ─────────────────────────────────────────

  Widget _buildPieceList() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingXL,
        vertical: Chess2Theme.spacingS,
      ),
      child: Column(
        children: PieceType.draftable.map((type) {
          final count = _army.countOf(type);
          final canAdd = count < type.maxCount &&
              _budget + type.cost <= GameConstants.totalBudget &&
              _pieceCount + 1 <= GameConstants.maxNonKingPieces;
          final canRemove = count > 0;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Chess2Theme.spacingS),
              child: _PieceCard(
                type: type,
                count: count,
                canAdd: canAdd,
                canRemove: canRemove,
                onAdd: () => _addPiece(type),
                onRemove: () => _removePiece(type),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Preset Card Widget ────────────────────────────────────

class _PresetCard extends StatelessWidget {
  final Army army;
  final bool isSelected;
  final VoidCallback onTap;

  const _PresetCard({
    required this.army,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Chess2Theme.animFast,
        width: 130,
        padding: const EdgeInsets.symmetric(
          horizontal: Chess2Theme.spacingL,
          vertical: Chess2Theme.spacingS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFCA28) : const Color(0xFFF3E5D8),
          borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
          border: Border.all(
            color: isSelected ? const Color(0xFFF57C00) : const Color(0xFFD7CCC8),
            width: isSelected ? 2.5 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Chess2Theme.gold.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 1,
                  )
                ]
              : Chess2Theme.softShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              army.name,
              style: Chess2Theme.buttonTextSmall.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF4E342E),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.people_outline_rounded,
                  size: 11,
                  color: const Color(0xFF5D4037),
                ),
                const SizedBox(width: 3),
                Text(
                  '${army.totalPieces + 1} Taş',
                  style: Chess2Theme.caption.copyWith(
                    color: const Color(0xFF5D4037),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Piece Card Widget ─────────────────────────────────────

class _PieceCard extends StatelessWidget {
  final PieceType type;
  final int count;
  final bool canAdd;
  final bool canRemove;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _PieceCard({
    required this.type,
    required this.count,
    required this.canAdd,
    required this.canRemove,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasCount = count > 0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingM,
        vertical: Chess2Theme.spacingS,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5D8),
        borderRadius: BorderRadius.circular(Chess2Theme.cardBorderRadius),
        border: Border.all(
          color: hasCount
              ? const Color(0xFFF57C00)
              : const Color(0xFFD7CCC8),
          width: hasCount ? 2 : 2,
        ),
        boxShadow: hasCount
            ? [
                BoxShadow(
                  color: Chess2Theme.gold.withValues(alpha: 0.1),
                  blurRadius: 10,
                ),
                ...Chess2Theme.softShadow,
              ]
            : Chess2Theme.softShadow,
      ),
      child: Row(
        children: [
          // Piece symbol inside a premium circular shield frame
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: hasCount ? const Color(0xFFFFCA28) : const Color(0xFFD7CCC8),
              shape: BoxShape.circle,
              border: Border.all(
                color: hasCount ? const Color(0xFFF57C00) : const Color(0xFFA1887F),
                width: 2,
              ),
              boxShadow: hasCount
                  ? [
                      BoxShadow(
                        color: Chess2Theme.gold.withValues(alpha: 0.3),
                        blurRadius: 8,
                      )
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                type.symbol,
                style: TextStyle(
                  fontSize: 24,
                  color: const Color(0xFF4E342E),
                ),
              ),
            ),
          ),

          const SizedBox(width: Chess2Theme.spacingL),

          // Name, role, cost
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      type.displayName,
                      style: Chess2Theme.titleSmall.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF4E342E),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Chess2Theme.gold.withValues(alpha: 0.15),
                        borderRadius:
                            BorderRadius.circular(Chess2Theme.radiusRound),
                        border: Border.all(
                          color: Chess2Theme.gold.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        '${type.cost} Puan',
                        style: Chess2Theme.caption.copyWith(
                          color: Chess2Theme.gold,
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${type.roleText} (Maks: ${type.maxCount})',
                  style: Chess2Theme.bodySmall.copyWith(
                    fontSize: 12,
                    color: const Color(0xFF5D4037),
                  ),
                ),
              ],
            ),
          ),

          // Count + buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Minus button
              _CountButton(
                icon: Icons.remove_rounded,
                enabled: canRemove,
                onTap: onRemove,
              ),
              // Count
              Container(
                width: 32,
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: Chess2Theme.animFast,
                  child: Text(
                    '$count',
                    key: ValueKey('${type.name}_$count'),
                    style: Chess2Theme.titleSmall.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: hasCount ? const Color(0xFFF57F17) : const Color(0xFFBCAAA4),
                    ),
                  ),
                ),
              ),
              // Plus button
              _CountButton(
                icon: Icons.add_rounded,
                enabled: canAdd,
                onTap: onAdd,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small circular +/- button with a 3D bevel clicky effect.
class _CountButton extends StatefulWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CountButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_CountButton> createState() => _CountButtonState();
}

class _CountButtonState extends State<_CountButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final bevelHeight = 2.0;

    return GestureDetector(
      onTapDown: (_) {
        if (enabled) setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        if (enabled) {
          setState(() => _isPressed = false);
          widget.onTap();
        }
      },
      onTapCancel: () {
        if (enabled) setState(() => _isPressed = false);
      },
      child: AnimatedOpacity(
        duration: Chess2Theme.animFast,
        opacity: enabled ? 1.0 : 0.3,
        child: SizedBox(
          width: 34,
          height: 34 + bevelHeight,
          child: Stack(
            children: [
              // Bevel
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                top: bevelHeight,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: enabled ? const Color(0xFF0F3B7A) : Colors.black,
                  ),
                ),
              ),
              // Face
              AnimatedPositioned(
                duration: const Duration(milliseconds: 50),
                top: _isPressed ? bevelHeight : 0,
                bottom: _isPressed ? 0 : bevelHeight,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: enabled ? Chess2Theme.blueButtonGradient : null,
                    color: enabled ? null : Chess2Theme.deepNavy,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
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
