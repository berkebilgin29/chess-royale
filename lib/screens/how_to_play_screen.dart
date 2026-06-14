import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_panel.dart';
import 'package:chess2/game/piece_type.dart';

/// How-to-play tutorial screen explaining game rules in Turkish.
///
/// Presents rules in stylized Chess2Panel sections with piece token
/// illustrations. Fully scrollable for various content lengths.
class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({super.key});

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: Chess2Theme.animSlow,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: Chess2Theme.menuBackgroundGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Chess2Theme.spacingL,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: Chess2Theme.spacingM),
                        _buildBudgetSection(),
                        const SizedBox(height: Chess2Theme.spacingL),
                        _buildCostTable(),
                        const SizedBox(height: Chess2Theme.spacingL),
                        _buildPlacementSection(),
                        const SizedBox(height: Chess2Theme.spacingL),
                        _buildBattleSection(),
                        const SizedBox(height: Chess2Theme.spacingL),
                        _buildWinSection(),
                        const SizedBox(height: Chess2Theme.spacingXXL),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Chess2Theme.spacingL,
        vertical: Chess2Theme.spacingM,
      ),
      child: Row(
        children: [
          _BackButton(onPressed: () => Navigator.of(context).pop()),
          Expanded(
            child: Text(
              'NASIL OYNANIR?',
              style: Chess2Theme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildBudgetSection() {
    return Chess2Panel(
      title: 'Ordu Bütçesi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RuleRow(
            icon: Icons.monetization_on_rounded,
            iconColor: Chess2Theme.gold,
            text: '20 puan bütçeyle ordunu kur',
          ),
          const SizedBox(height: Chess2Theme.spacingS),
          _RuleRow(
            icon: Icons.star_rounded,
            iconColor: Chess2Theme.gold,
            text: 'Şah bedava ve zorunlu',
          ),
          const SizedBox(height: Chess2Theme.spacingS),
          _RuleRow(
            icon: Icons.groups_rounded,
            iconColor: Chess2Theme.royalBlue,
            text: 'En fazla 11 taş (Şah hariç)',
          ),
        ],
      ),
    );
  }

  Widget _buildCostTable() {
    return Chess2Panel(
      title: 'Taş Maliyetleri',
      child: Column(
        children: [
          _CostRow(
            symbol: PieceType.pawn.symbol,
            name: PieceType.pawn.displayName,
            cost: '1',
            description: PieceType.pawn.roleText,
          ),
          _costDivider(),
          _CostRow(
            symbol: PieceType.knight.symbol,
            name: PieceType.knight.displayName,
            cost: '3',
            description: PieceType.knight.roleText,
          ),
          _costDivider(),
          _CostRow(
            symbol: PieceType.bishop.symbol,
            name: PieceType.bishop.displayName,
            cost: '3',
            description: PieceType.bishop.roleText,
          ),
          _costDivider(),
          _CostRow(
            symbol: PieceType.rook.symbol,
            name: PieceType.rook.displayName,
            cost: '5',
            description: PieceType.rook.roleText,
          ),
          _costDivider(),
          _CostRow(
            symbol: PieceType.queen.symbol,
            name: PieceType.queen.displayName,
            cost: '9',
            description: PieceType.queen.roleText,
          ),
          _costDivider(),
          _CostRow(
            symbol: PieceType.king.symbol,
            name: PieceType.king.displayName,
            cost: 'Bedava',
            description: PieceType.king.roleText,
            isSpecial: true,
          ),
        ],
      ),
    );
  }

  Widget _costDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Divider(
        color: Colors.white.withValues(alpha: 0.06),
        height: 1,
      ),
    );
  }

  Widget _buildPlacementSection() {
    return Chess2Panel(
      title: 'Yerleştirme',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RuleRow(
            icon: Icons.grid_view_rounded,
            iconColor: Chess2Theme.royalBlue,
            text: 'Alt 2 sıraya taşlarını yerleştir',
          ),
          const SizedBox(height: Chess2Theme.spacingS),
          _RuleRow(
            icon: Icons.check_circle_outline_rounded,
            iconColor: Chess2Theme.emeraldLight,
            text: 'Boş hücre bırakabilirsin',
          ),
          const SizedBox(height: Chess2Theme.spacingS),
          _RuleRow(
            icon: Icons.visibility_off_rounded,
            iconColor: Chess2Theme.opponentAccent,
            text: 'Rakip yerleşimini göremezsin',
          ),
        ],
      ),
    );
  }

  Widget _buildBattleSection() {
    return Chess2Panel(
      title: 'Savaş',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RuleRow(
            icon: Icons.visibility_rounded,
            iconColor: Chess2Theme.emeraldLight,
            text: 'Rakip ordusunu gör',
          ),
          const SizedBox(height: Chess2Theme.spacingS),
          _RuleRow(
            icon: Icons.touch_app_rounded,
            iconColor: Chess2Theme.goldAccent,
            text: 'Taşını seç ve hamle yap',
          ),
          const SizedBox(height: Chess2Theme.spacingS),
          _RuleRow(
            icon: Icons.swap_horiz_rounded,
            iconColor: Chess2Theme.cream,
            text: 'Sırayla hamle yaparsınız',
          ),
        ],
      ),
    );
  }

  Widget _buildWinSection() {
    return Chess2Panel(
      title: 'Kazanma',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Chess2Theme.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
                  border: Border.all(
                    color: Chess2Theme.gold.withValues(alpha: 0.3),
                  ),
                ),
                child: const Center(
                  child: Text('♚', style: TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: Chess2Theme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rakibin şahını ele geçir!',
                      style: Chess2Theme.body.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Chess2Theme.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Şah alınırsa oyun biter',
                      style: Chess2Theme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A single rule row with icon and text.
class _RuleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _RuleRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: Chess2Theme.spacingM),
        Expanded(
          child: Text(
            text,
            style: Chess2Theme.body.copyWith(fontSize: 15),
          ),
        ),
      ],
    );
  }
}

/// A row in the cost table showing piece symbol, name, cost, and description.
class _CostRow extends StatelessWidget {
  final String symbol;
  final String name;
  final String cost;
  final String description;
  final bool isSpecial;

  const _CostRow({
    required this.symbol,
    required this.name,
    required this.cost,
    required this.description,
    this.isSpecial = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Chess2Theme.spacingS),
      child: Row(
        children: [
          // Piece token
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isSpecial
                  ? Chess2Theme.gold.withValues(alpha: 0.15)
                  : Chess2Theme.deepNavy.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(Chess2Theme.radiusS),
              border: Border.all(
                color: isSpecial
                    ? Chess2Theme.gold.withValues(alpha: 0.4)
                    : Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Center(
              child: Text(
                symbol,
                style: TextStyle(
                  fontSize: 22,
                  color: isSpecial ? Chess2Theme.gold : Chess2Theme.cream,
                ),
              ),
            ),
          ),
          const SizedBox(width: Chess2Theme.spacingM),
          // Name + description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Chess2Theme.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isSpecial ? Chess2Theme.gold : Colors.white,
                  ),
                ),
                Text(
                  description,
                  style: Chess2Theme.bodySmall.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          // Cost badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isSpecial
                  ? Chess2Theme.gold.withValues(alpha: 0.2)
                  : Chess2Theme.royalBlue.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
              border: Border.all(
                color: isSpecial
                    ? Chess2Theme.gold.withValues(alpha: 0.5)
                    : Chess2Theme.royalBlue.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              cost,
              style: Chess2Theme.body.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: isSpecial ? Chess2Theme.gold : Chess2Theme.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Styled back button for navigation.
class _BackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _BackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Chess2Theme.deepNavy.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
          border: Border.all(
            color: Chess2Theme.gold.withValues(alpha: 0.2),
          ),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Chess2Theme.cream,
          size: 20,
        ),
      ),
    );
  }
}
