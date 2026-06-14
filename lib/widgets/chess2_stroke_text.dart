import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Renders cartoon-style text with a thick outer stroke outline.
///
/// Uses the Google Font "Lilita One" for a chunky, rounded game UI feel.
class Chess2StrokeText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fillColor;
  final Color outlineColor;
  final double strokeWidth;
  final TextAlign textAlign;
  final Shadow? shadow;

  const Chess2StrokeText(
    this.text, {
    super.key,
    required this.fontSize,
    this.fillColor = const Color(0xFFFFFDF0), // Light cream
    this.outlineColor = const Color(0xFF0F2B48), // Dark outline
    this.strokeWidth = 5.0,
    this.textAlign = TextAlign.center,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.lilitaOne(
      fontSize: fontSize,
      fontWeight: FontWeight.normal,
      letterSpacing: 0.5,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        // 1. Outline Layer
        Text(
          text,
          textAlign: textAlign,
          style: baseStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = outlineColor,
            shadows: shadow != null ? [shadow!] : null,
          ),
        ),
        // 2. Fill Layer
        Text(
          text,
          textAlign: textAlign,
          style: baseStyle.copyWith(
            color: fillColor,
          ),
        ),
      ],
    );
  }
}
