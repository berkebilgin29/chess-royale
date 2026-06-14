import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';
import 'package:chess2/widgets/chess2_stroke_text.dart';

/// A glossy, gradient-based button with press animation.
///
/// Supports gold (primary), blue (secondary), and red (danger) gradients,
/// optional leading icon, disabled state, and a small size variant.
class Chess2Button extends StatefulWidget {
  /// Button label text.
  final String label;

  /// Callback when tapped. If null or [enabled] is false, button is disabled.
  final VoidCallback? onPressed;

  /// Gradient background. Defaults to [Chess2Theme.goldButtonGradient].
  final LinearGradient? gradient;

  /// Whether the button is enabled. Overrides [onPressed] null-check visually.
  final bool enabled;

  /// Optional leading icon displayed before the label.
  final IconData? icon;

  /// If true, uses a compact height and smaller text.
  final bool isSmall;

  const Chess2Button({
    super.key,
    required this.label,
    this.onPressed,
    this.gradient,
    this.enabled = true,
    this.icon,
    this.isSmall = false,
  });

  /// Convenience constructor for a secondary (blue) button.
  const Chess2Button.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.icon,
    this.isSmall = false,
  }) : gradient = Chess2Theme.blueButtonGradient;

  /// Convenience constructor for a danger (red) button.
  const Chess2Button.danger({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.icon,
    this.isSmall = false,
  }) : gradient = Chess2Theme.redButtonGradient;

  @override
  State<Chess2Button> createState() => _Chess2ButtonState();
}

class _Chess2ButtonState extends State<Chess2Button>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _isPressed = false;

  bool get _isEnabled => widget.enabled && widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (!_isEnabled) return;
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onPressed?.call();
  }

  void _handleTapCancel() {
    if (!_isEnabled) return;
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = widget.gradient ?? Chess2Theme.goldButtonGradient;
    final height =
        widget.isSmall ? Chess2Theme.buttonHeightSmall : Chess2Theme.buttonHeight;

    // Get bevel color based on gradient type
    Color bevelColor;
    if (!_isEnabled) {
      bevelColor = const Color(0xFF424242);
    } else if (widget.gradient == Chess2Theme.blueButtonGradient) {
      bevelColor = const Color(0xFF0F52BA);
    } else if (widget.gradient == Chess2Theme.redButtonGradient) {
      bevelColor = const Color(0xFFB32F0C);
    } else {
      // Default gold
      bevelColor = const Color(0xFFC78F00);
    }

    final bevelHeight = widget.isSmall ? 4.0 : 6.0;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: AnimatedOpacity(
          duration: Chess2Theme.animFast,
          opacity: _isEnabled ? 1.0 : 0.6,
          child: SizedBox(
            height: height + bevelHeight,
            child: Stack(
              children: [
                // 3D Bevel Base Layer
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  top: bevelHeight,
                  child: Container(
                    decoration: BoxDecoration(
                      color: bevelColor,
                      borderRadius:
                          BorderRadius.circular(Chess2Theme.buttonBorderRadius),
                      border: Border.all(
                        color: const Color(0xFF241B18),
                        width: 3.0,
                      ),
                      boxShadow: _isEnabled && !_isPressed
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                blurRadius: 6,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
                // Button Face Layer (translates down when pressed)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 60),
                  top: _isPressed ? bevelHeight : 0,
                  bottom: _isPressed ? 0 : bevelHeight,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: _isEnabled
                          ? effectiveGradient
                          : const LinearGradient(
                              colors: [Color(0xFF757575), Color(0xFF616161)],
                            ),
                      borderRadius:
                          BorderRadius.circular(Chess2Theme.buttonBorderRadius),
                      border: Border.all(
                        color: const Color(0xFF241B18),
                        width: 3.0,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Top glossy highlight
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: (height - bevelHeight) * 0.45,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(
                                    Chess2Theme.buttonBorderRadius - 3),
                                topRight: Radius.circular(
                                    Chess2Theme.buttonBorderRadius - 3),
                              ),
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
                        // Content
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (widget.icon != null) ...[
                                  Icon(
                                    widget.icon,
                                    color: Colors.white,
                                    size: widget.isSmall ? 18 : 22,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0xFF241B18),
                                        blurRadius: 4,
                                        offset: Offset(0, 1.5),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Chess2StrokeText(
                                  widget.label,
                                  fontSize: widget.isSmall ? 14 : 18,
                                  fillColor: Colors.white,
                                  outlineColor: const Color(0xFF241B18),
                                  strokeWidth: 4.5,
                                ),
                              ],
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
        ),
      ),
    );
  }
}
