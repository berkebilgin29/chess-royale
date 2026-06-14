import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chess2/theme/chess2_theme.dart';

/// Mobile-game-style bottom navigation bar with 4 items.
///
/// Items: Home (Ana Menü), Decks (Ordular), Battle (Savaş), Profile (Profil).
/// The selected item gets a gold accent with a glowing indicator.
class BottomNavBar extends StatelessWidget {
  /// Currently selected tab index (0–3).
  final int currentIndex;

  /// Callback when a tab is tapped, providing the new index.
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_rounded, activeIcon: Icons.home_rounded, label: 'Ana Menü'),
    _NavItem(icon: Icons.style_outlined, activeIcon: Icons.style_rounded, label: 'Ordular'),
    _NavItem(icon: Icons.local_fire_department_outlined, activeIcon: Icons.local_fire_department_rounded, label: 'Savaş'),
    _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(
        top: Chess2Theme.spacingS,
        bottom: Chess2Theme.spacingXS,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF142850), Color(0xFF0D1B3E)],
        ),
        border: Border(
          top: BorderSide(
            color: Chess2Theme.gold.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(_items.length, (index) {
            return Expanded(
              child: _NavBarItem(
                item: _items[index],
                isSelected: currentIndex == index,
                onTap: () => onTap(index),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: Chess2Theme.animFast,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Top active indicator bar ──
            AnimatedContainer(
              duration: Chess2Theme.animNormal,
              curve: Curves.easeOut,
              width: isSelected ? 28 : 0,
              height: 3,
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: Chess2Theme.gold,
                borderRadius: BorderRadius.circular(2),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Chess2Theme.gold.withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
            ),
            // ── Icon ──
            AnimatedSwitcher(
              duration: Chess2Theme.animFast,
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey(isSelected),
                size: 26,
                color: isSelected
                    ? Chess2Theme.gold
                    : Colors.white.withValues(alpha: 0.45),
              ),
            ),
            const SizedBox(height: 4),
            // ── Label ──
            Text(
              item.label,
              style: GoogleFonts.fredoka(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Chess2Theme.gold
                    : Colors.white.withValues(alpha: 0.4),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
