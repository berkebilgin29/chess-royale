import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chess2/theme/chess2_theme.dart';

/// A premium vector logo widget for chess2.
///
/// Renders two crossed broadswords behind a royal gold-rimmed shield,
/// with a golden crown in the center. Supports custom sizes.
class Chess2Logo extends StatelessWidget {
  /// The size (width/height) of the logo.
  final double size;

  const Chess2Logo({
    super.key,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Chess2Theme.gold.withValues(alpha: 0.25),
            blurRadius: size * 0.3,
            spreadRadius: size * 0.04,
          ),
        ],
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _Chess2LogoPainter(),
      ),
    );
  }
}

class _Chess2LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = min(size.width, size.height) / 2;

    // 1. Draw Crossed Swords
    _drawCrossedSwords(canvas, cx, cy, radius);

    // 2. Draw Shield
    _drawShield(canvas, cx, cy, radius);

    // 3. Draw Crown
    _drawCrown(canvas, cx, cy, radius);
  }

  void _drawCrossedSwords(Canvas canvas, double cx, double cy, double radius) {
    final bladePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE0E0E0), Color(0xFF9E9E9E), Color(0xFFF5F5F5)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius))
      ..style = PaintingStyle.fill;

    final hiltPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD100), Color(0xFFFFB300), Color(0xFFE08B00)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius * 0.8))
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = const Color(0xFF424242)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw sword 1: Top-Left to Bottom-Right
    _drawSingleSword(canvas, cx, cy, radius, -pi / 4, bladePaint, hiltPaint, darkPaint);

    // Draw sword 2: Top-Right to Bottom-Left
    _drawSingleSword(canvas, cx, cy, radius, pi / 4, bladePaint, hiltPaint, darkPaint);
  }

  void _drawSingleSword(
    Canvas canvas,
    double cx,
    double cy,
    double radius,
    double angle,
    Paint bladePaint,
    Paint hiltPaint,
    Paint darkPaint,
  ) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);

    final len = radius * 1.05;
    final width = radius * 0.08;
    final guardWidth = radius * 0.24;
    final guardHeight = radius * 0.06;

    // Blade path (pointing upwards along negative Y-axis)
    final bladePath = Path()
      ..moveTo(-width / 2, -len + radius * 0.25)
      ..lineTo(-width / 2, 0)
      ..lineTo(width / 2, 0)
      ..lineTo(width / 2, -len + radius * 0.25)
      ..lineTo(0, -len) // tip
      ..close();

    // Hilt / Grip path (pointing downwards along positive Y-axis)
    final gripPath = Path()
      ..moveTo(-width * 0.4, 0)
      ..lineTo(-width * 0.4, radius * 0.32)
      ..lineTo(width * 0.4, radius * 0.32)
      ..lineTo(width * 0.4, 0)
      ..close();

    // Crossguard (at Y = 0)
    final guardPath = Path()
      ..moveTo(-guardWidth / 2, -guardHeight / 2)
      ..lineTo(-guardWidth / 2, guardHeight / 2)
      ..lineTo(guardWidth / 2, guardHeight / 2)
      ..lineTo(guardWidth / 2, -guardHeight / 2)
      ..close();

    // Pommel (circle at the bottom of grip)
    final pommelPath = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, radius * 0.35), radius: radius * 0.06));

    // Draw elements
    canvas.drawPath(bladePath, bladePaint);
    canvas.drawPath(bladePath, darkPaint);

    canvas.drawPath(gripPath, hiltPaint);
    canvas.drawPath(gripPath, darkPaint);

    canvas.drawPath(guardPath, hiltPaint);
    canvas.drawPath(guardPath, darkPaint);

    canvas.drawPath(pommelPath, hiltPaint);
    canvas.drawPath(pommelPath, darkPaint);

    canvas.restore();
  }

  void _drawShield(Canvas canvas, double cx, double cy, double radius) {
    final w = radius * 1.15;
    final h = radius * 1.35;

    // Outer gold border path
    final shieldPath = Path();
    _buildShieldPath(shieldPath, cx, cy, w, h);

    final outerBorderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE054), Color(0xFFFFB300), Color(0xFFE08B00)],
      ).createShader(Rect.fromLTWH(cx - w / 2, cy - h / 2, w, h))
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    // Draw shield shadow slightly offset
    canvas.save();
    canvas.translate(0, 4);
    canvas.drawPath(shieldPath, shadowPaint);
    canvas.restore();

    // Draw outer golden frame
    canvas.drawPath(shieldPath, outerBorderPaint);

    // Inner crimson shield path (slightly smaller)
    final innerW = w * 0.88;
    final innerH = h * 0.88;
    final innerShieldPath = Path();
    _buildShieldPath(innerShieldPath, cx, cy + (h - innerH) * 0.05, innerW, innerH);

    final innerFillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFF4D4D), Color(0xFFE31B23), Color(0xFFB30D14)],
      ).createShader(Rect.fromLTWH(cx - innerW / 2, cy - innerH / 2, innerW, innerH))
      ..style = PaintingStyle.fill;

    canvas.drawPath(innerShieldPath, innerFillPaint);

    // Bevel highlights inside shield
    final borderPaint = Paint()
      ..color = const Color(0xFFFFD100).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(innerShieldPath, borderPaint);
  }

  void _buildShieldPath(Path path, double cx, double cy, double w, double h) {
    final topY = cy - h / 2;
    final midY = cy + h * 0.05;
    final botY = cy + h / 2;

    path.moveTo(cx, topY + h * 0.05); // Top center dip
    
    // Top-right bezier dip
    path.quadraticBezierTo(cx + w / 4, topY - h * 0.02, cx + w / 2, topY + h * 0.05);
    
    // Right side down to mid-line
    path.lineTo(cx + w / 2, midY);
    
    // Bottom-right curve to tip
    path.quadraticBezierTo(cx + w / 2, cy + h * 0.3, cx, botY);
    
    // Bottom-left curve to tip
    path.quadraticBezierTo(cx - w / 2, cy + h * 0.3, cx - w / 2, midY);
    
    // Left side up to top-left corner
    path.lineTo(cx - w / 2, topY + h * 0.05);
    
    // Top-left bezier dip
    path.quadraticBezierTo(cx - w / 4, topY - h * 0.02, cx, topY + h * 0.05);
    
    path.close();
  }

  void _drawCrown(Canvas canvas, double cx, double cy, double radius) {
    final w = radius * 0.5;
    final h = radius * 0.38;
    final topY = cy - h * 0.55;
    final botY = cy + h * 0.38;

    final crownPath = Path()
      ..moveTo(cx - w / 2, botY) // Bottom left
      ..lineTo(cx + w / 2, botY) // Bottom right
      ..lineTo(cx + w * 0.45, topY + h * 0.4) // Up to right corner peak
      ..lineTo(cx + w * 0.32, topY) // Up to right outer peak
      ..lineTo(cx + w * 0.16, topY + h * 0.3) // Down to right inner valley
      ..lineTo(cx, topY - h * 0.15) // Up to tall center peak
      ..lineTo(cx - w * 0.16, topY + h * 0.3) // Down to left inner valley
      ..lineTo(cx - w * 0.32, topY) // Up to left outer peak
      ..lineTo(cx - w * 0.45, topY + h * 0.4) // Down to left corner peak
      ..close();

    final crownPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE054), Color(0xFFFFB300), Color(0xFFD4A000)],
      ).createShader(Rect.fromLTWH(cx - w / 2, topY, w, h))
      ..style = PaintingStyle.fill;

    final darkStroke = Paint()
      ..color = const Color(0xFF7F4400)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawPath(crownPath, crownPaint);
    canvas.drawPath(crownPath, darkStroke);

    // Add tiny jewels at peaks
    final jewelPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final jewelShadow = Paint()
      ..color = const Color(0xFFD4A000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Center peak jewel
    canvas.drawCircle(Offset(cx, topY - h * 0.15), radius * 0.035, jewelPaint);
    canvas.drawCircle(Offset(cx, topY - h * 0.15), radius * 0.035, jewelShadow);

    // Left outer peak jewel
    canvas.drawCircle(Offset(cx - w * 0.32, topY), radius * 0.025, jewelPaint);
    canvas.drawCircle(Offset(cx - w * 0.32, topY), radius * 0.025, jewelShadow);

    // Right outer peak jewel
    canvas.drawCircle(Offset(cx + w * 0.32, topY), radius * 0.025, jewelPaint);
    canvas.drawCircle(Offset(cx + w * 0.32, topY), radius * 0.025, jewelShadow);

    // Base band decoration (draw 3 ruby circles at the bottom of the crown)
    final rubyPaint = Paint()
      ..color = const Color(0xFFE31B23)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(cx, botY - h * 0.15), radius * 0.025, rubyPaint);
    canvas.drawCircle(Offset(cx - w * 0.22, botY - h * 0.15), radius * 0.02, rubyPaint);
    canvas.drawCircle(Offset(cx + w * 0.22, botY - h * 0.15), radius * 0.02, rubyPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
