import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_panel.dart';
import 'package:chess2/services/save_service.dart';

/// Player profile screen showing stats, rating, and editable name.
///
/// All data is loaded from [SaveService]. Uses a stat grid
/// with styled StatCard widgets and a gold-bordered avatar circle.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final _save = SaveService.instance;

  late String _playerName;
  late int _rating;
  late int _wins;
  late int _losses;
  late int _totalMatches;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Chess2Theme.animSlow,
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));
    _animController.forward();

    _loadData();
  }

  void _loadData() {
    _playerName = _save.getPlayerName();
    _rating = _save.getRating();
    _wins = _save.getWins();
    _losses = _save.getLosses();
    _totalMatches = _save.getTotalMatches();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showEditNameDialog() {
    final controller = TextEditingController(text: _playerName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Chess2Theme.midNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Chess2Theme.radiusL),
          side: BorderSide(color: Chess2Theme.gold.withValues(alpha: 0.3)),
        ),
        title: Text(
          'İSMİNİ DEĞİŞTİR',
          style: Chess2Theme.titleSmall.copyWith(color: Chess2Theme.gold),
          textAlign: TextAlign.center,
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 16,
          style: Chess2Theme.body.copyWith(fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Yeni isim...',
            hintStyle: Chess2Theme.subtitle,
            filled: true,
            fillColor: Chess2Theme.deepNavy.withValues(alpha: 0.5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
              borderSide: BorderSide(
                color: Chess2Theme.gold.withValues(alpha: 0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
              borderSide: BorderSide(
                color: Chess2Theme.gold.withValues(alpha: 0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
              borderSide: const BorderSide(color: Chess2Theme.gold),
            ),
            counterStyle: Chess2Theme.caption,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'İPTAL',
              style: Chess2Theme.buttonTextSmall.copyWith(
                color: Chess2Theme.cream,
              ),
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                _save.setPlayerName(newName);
                setState(() => _playerName = newName);
              }
              Navigator.of(ctx).pop();
            },
            child: Text(
              'KAYDET',
              style: Chess2Theme.buttonTextSmall.copyWith(
                color: Chess2Theme.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double get _winRate {
    if (_totalMatches == 0) return 0;
    return (_wins / _totalMatches) * 100;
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
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(Chess2Theme.spacingL),
                      child: Column(
                        children: [
                          const SizedBox(height: Chess2Theme.spacingM),
                          _buildAvatar(),
                          const SizedBox(height: Chess2Theme.spacingL),
                          _buildNameSection(),
                          const SizedBox(height: Chess2Theme.spacingS),
                          _buildRatingBadge(),
                          const SizedBox(height: Chess2Theme.spacingXL),
                          _buildStatsGrid(),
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
              'PROFİL',
              style: Chess2Theme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: Chess2Theme.cardGradient,
        border: Border.all(color: Chess2Theme.gold, width: 3),
        boxShadow: Chess2Theme.goldGlow,
      ),
      child: const Center(
        child: Text(
          '♔',
          style: TextStyle(fontSize: 52),
        ),
      ),
    );
  }

  Widget _buildNameSection() {
    return GestureDetector(
      onTap: _showEditNameDialog,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _playerName,
            style: Chess2Theme.titleMedium.copyWith(fontSize: 26),
          ),
          const SizedBox(width: Chess2Theme.spacingS),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Chess2Theme.gold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(Chess2Theme.radiusS),
            ),
            child: Icon(
              Icons.edit_rounded,
              color: Chess2Theme.gold.withValues(alpha: 0.7),
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        gradient: Chess2Theme.goldButtonGradient,
        borderRadius: BorderRadius.circular(Chess2Theme.radiusRound),
        boxShadow: Chess2Theme.goldGlow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 20),
          const SizedBox(width: Chess2Theme.spacingS),
          Text(
            '$_rating',
            style: Chess2Theme.titleSmall.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'ELO',
            style: Chess2Theme.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Chess2Panel(
      title: 'İstatistikler',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Toplam Maç',
                  value: '$_totalMatches',
                  icon: Icons.sports_esports_rounded,
                  iconColor: Chess2Theme.royalBlue,
                ),
              ),
              const SizedBox(width: Chess2Theme.spacingM),
              Expanded(
                child: _StatCard(
                  label: 'Galibiyet',
                  value: '$_wins',
                  icon: Icons.military_tech_rounded,
                  iconColor: Chess2Theme.emeraldLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: Chess2Theme.spacingM),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Mağlubiyet',
                  value: '$_losses',
                  icon: Icons.shield_rounded,
                  iconColor: Chess2Theme.crimson,
                ),
              ),
              const SizedBox(width: Chess2Theme.spacingM),
              Expanded(
                child: _StatCard(
                  label: 'Kazanma Oranı',
                  value: '${_winRate.toStringAsFixed(1)}%',
                  icon: Icons.pie_chart_rounded,
                  iconColor: Chess2Theme.goldAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A single stat card in the profile grid.
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Chess2Theme.cardPaddingSmall),
      decoration: BoxDecoration(
        color: Chess2Theme.deepNavy.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: Chess2Theme.spacingXS),
          Text(value, style: Chess2Theme.statNumber),
          const SizedBox(height: 2),
          Text(
            label,
            style: Chess2Theme.statLabel,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Styled back button.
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
