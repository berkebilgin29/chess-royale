import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_button.dart';
import 'package:chess2/widgets/chess2_panel.dart';
import 'package:chess2/services/save_service.dart';

/// Settings screen with themed toggle switches and reset functionality.
///
/// All settings are persisted via [SaveService]. Styled as a game
/// settings panel rather than plain Material switches.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  late bool _soundEnabled;
  late bool _animationsEnabled;
  late bool _showCoordinates;

  final _save = SaveService.instance;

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

    _soundEnabled = _save.getSoundEnabled();
    _animationsEnabled = _save.getAnimationsEnabled();
    _showCoordinates = _save.getShowCoordinates();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _toggleSound(bool value) {
    setState(() => _soundEnabled = value);
    _save.setSettings(soundEnabled: value);
  }

  void _toggleAnimations(bool value) {
    setState(() => _animationsEnabled = value);
    _save.setSettings(animationsEnabled: value);
  }

  void _toggleCoordinates(bool value) {
    setState(() => _showCoordinates = value);
    _save.setSettings(showCoordinates: value);
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Chess2Theme.midNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Chess2Theme.radiusL),
          side: BorderSide(color: Chess2Theme.gold.withValues(alpha: 0.3)),
        ),
        title: Text(
          'VERİLERİ SIFIRLA',
          style: Chess2Theme.titleSmall.copyWith(color: Chess2Theme.crimson),
          textAlign: TextAlign.center,
        ),
        content: Text(
          'Tüm veriler silinecek ve varsayılana dönecek.\nBu işlem geri alınamaz!',
          style: Chess2Theme.body,
          textAlign: TextAlign.center,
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
            onPressed: () async {
              await _save.resetAll();
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              setState(() {
                _soundEnabled = true;
                _animationsEnabled = true;
                _showCoordinates = false;
              });
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Tüm veriler sıfırlandı.'),
                    backgroundColor: Chess2Theme.burgundy,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Chess2Theme.radiusS),
                    ),
                  ),
                );
              }
            },
            child: Text(
              'SIFIRLA',
              style: Chess2Theme.buttonTextSmall.copyWith(
                color: Chess2Theme.crimson,
              ),
            ),
          ),
        ],
      ),
    );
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
                    padding: const EdgeInsets.all(Chess2Theme.spacingL),
                    child: Column(
                      children: [
                        const SizedBox(height: Chess2Theme.spacingM),
                        _buildSettingsPanel(),
                        const SizedBox(height: Chess2Theme.spacingXXL),
                        _buildResetSection(),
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
              'AYARLAR',
              style: Chess2Theme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48), // balance back button
        ],
      ),
    );
  }

  Widget _buildSettingsPanel() {
    return Chess2Panel(
      title: 'Tercihler',
      child: Column(
        children: [
          _SettingToggle(
            icon: Icons.volume_up_rounded,
            label: 'Ses',
            value: _soundEnabled,
            onChanged: _toggleSound,
          ),
          _divider(),
          _SettingToggle(
            icon: Icons.animation_rounded,
            label: 'Animasyonlar',
            value: _animationsEnabled,
            onChanged: _toggleAnimations,
          ),
          _divider(),
          _SettingToggle(
            icon: Icons.grid_on_rounded,
            label: 'Koordinatları Göster',
            value: _showCoordinates,
            onChanged: _toggleCoordinates,
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Chess2Theme.spacingXS),
      child: Divider(
        color: Colors.white.withValues(alpha: 0.08),
        height: 1,
      ),
    );
  }

  Widget _buildResetSection() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Chess2Button.danger(
            label: 'VERİLERİ SIFIRLA',
            icon: Icons.warning_amber_rounded,
            onPressed: _showResetDialog,
          ),
        ),
        const SizedBox(height: Chess2Theme.spacingS),
        Text(
          'Tüm istatistikleri ve ayarları sıfırlar',
          style: Chess2Theme.caption.copyWith(
            color: Chess2Theme.crimson.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// A styled toggle switch row for game settings.
class _SettingToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Chess2Theme.spacingS),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: value
                  ? Chess2Theme.gold.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(Chess2Theme.radiusM),
            ),
            child: Icon(
              icon,
              color: value ? Chess2Theme.gold : Chess2Theme.cream.withValues(alpha: 0.4),
              size: 22,
            ),
          ),
          const SizedBox(width: Chess2Theme.spacingM),
          Expanded(
            child: Text(
              label,
              style: Chess2Theme.body.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: value ? Colors.white : Colors.white60,
              ),
            ),
          ),
          _GameSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// A custom-styled switch that matches the game aesthetic.
class _GameSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _GameSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: Chess2Theme.animFast,
        width: 56,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: value ? Chess2Theme.goldButtonGradient : null,
          color: value ? null : Colors.white.withValues(alpha: 0.1),
          border: Border.all(
            color: value
                ? Chess2Theme.gold.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: Chess2Theme.gold.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: AnimatedAlign(
          duration: Chess2Theme.animFast,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? Colors.white : Colors.white.withValues(alpha: 0.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Styled back button with navy background and gold accent.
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
