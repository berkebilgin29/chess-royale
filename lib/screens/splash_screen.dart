import 'dart:async';
import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/services/save_service.dart';
import 'package:chess2/widgets/chess2_logo.dart';

/// Splash screen with fade-in logo, title, subtitle, and loading indicator.
///
/// Initializes [SaveService] and auto-navigates to '/main_menu' after 2.5s.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _initialize();
  }

  Future<void> _initialize() async {
    await SaveService.instance.init();

    // Start fade-in animation
    _fadeController.forward();

    // Auto-navigate after 2.5 seconds
    _navTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/main_menu');
      }
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: Chess2Theme.menuBackgroundGradient,
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Premium Vector Logo
                const Chess2Logo(size: 130),

                const SizedBox(height: Chess2Theme.spacingXL),

                // CHESS2 title
                ShaderMask(
                  shaderCallback: (bounds) =>
                      Chess2Theme.goldButtonGradient.createShader(bounds),
                  child: Text(
                    'CHESS2',
                    style: Chess2Theme.titleLarge.copyWith(
                      fontSize: 48,
                      letterSpacing: 6,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: Chess2Theme.spacingM),

                // Subtitle
                Text(
                  'Ordunu kur. Şahı ele geçir.',
                  style: Chess2Theme.subtitle.copyWith(
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: Chess2Theme.spacingHuge),

                // Loading indicator
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Chess2Theme.gold.withValues(alpha: 0.8),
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
}
