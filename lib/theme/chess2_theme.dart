import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central design system for chess2.
///
/// All visual constants are defined here for easy replacement
/// when final designer-made assets arrive.
class Chess2Theme {
  Chess2Theme._();

  // ─── Brand Colors ───────────────────────────────────────
  static const Color royalBlue = Color(0xFF007DC5); // Vibrant Hasbro/Toy Blue
  static const Color deepNavy = Color(0xFF081224);  // Rich dark background
  static const Color darkNavy = Color(0xFF040A17);  // Ultra dark indigo
  static const Color midNavy = Color(0xFF0D1B3E);   // Mid-tone navy
  static const Color lightNavy = Color(0xFF162A4A);  // Light navy accent

  static const Color gold = Color(0xFFFFC700);      // Canary Gold
  static const Color goldLight = Color(0xFFFFE054);
  static const Color goldDark = Color(0xFFD4A000);
  static const Color goldAccent = Color(0xFFFFB300);

  static const Color cream = Color(0xFFFFF7E6);     // Warm board cream
  static const Color ivory = Color(0xFFFFE5B4);
  static const Color warmWhite = Color(0xFFFAFAFA);

  static const Color burgundy = Color(0xFFB71C1C);
  static const Color darkRed = Color(0xFFC62828);
  static const Color crimson = Color(0xFFE31B23);   // Hasbro Brand Red

  static const Color emerald = Color(0xFF009639);   // Hasbro/Kelly Green
  static const Color emeraldLight = Color(0xFF00C853);

  static const Color surfaceLight = Color(0xFFF0F5FF);
  static const Color surfaceDark = Color(0xFF081224);

  // ─── Player / Opponent Colors ───────────────────────────
  static const Color playerPrimary = Color(0xFFFFF7E6);
  static const Color playerSecondary = Color(0xFFFFE5B4);
  static const Color playerAccent = Color(0xFFFFC700);
  static const Color playerGlow = Color(0x50FFC700);

  static const Color opponentPrimary = Color(0xFFE31B23);
  static const Color opponentSecondary = Color(0xFFC62828);
  static const Color opponentAccent = Color(0xFFFF5252);
  static const Color opponentGlow = Color(0x50E31B23);

  // ─── Board Colors ───────────────────────────────────────
  static const Color boardLight = Color(0xFFFFF2D6); // Warm cream tile
  static const Color boardDark = Color(0xFF2C5E8A);  // Contrast deep blue tile
  static const Color boardFrame = Color(0xFF12284C);
  static const Color boardFrameGold = Color(0xFFFFC700);

  static const Color highlightMove = Color(0x66007DC5); // High-contrast blue highlight
  static const Color highlightAttack = Color(0x88E31B23); // Red highlight
  static const Color highlightSelected = Color(0xAAFFC700); // Gold highlight
  static const Color highlightPlacement = Color(0x55007DC5);
  static const Color highlightLastMove = Color(0x44FFE054);

  static const Color fogOfWar = Color(0xDD081224);

  // ─── Gradients ──────────────────────────────────────────
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF081224), Color(0xFF0C295E), Color(0xFF0058A3)],
  );

  static const LinearGradient menuBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF081224), Color(0xFF0D1B3E), Color(0xFF162A4A)],
  );

  static const LinearGradient goldButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFE054), Color(0xFFFFB300), Color(0xFFE08B00)],
  );

  static const LinearGradient blueButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF33B3FF), Color(0xFF007DC5), Color(0xFF00558C)],
  );

  static const LinearGradient redButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF5252), Color(0xFFE31B23), Color(0xFFB30D14)],
  );

  static const LinearGradient panelGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF162A4A), Color(0xFF0D1B3E)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B365D), Color(0xFF0E1E38)],
  );

  static const LinearGradient winGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF007A3E), Color(0xFF009639), Color(0xFF2E7D32)],
  );

  static const LinearGradient loseGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFB30D14), Color(0xFFE31B23), Color(0xFFC62828)],
  );

  // ─── Shadows ────────────────────────────────────────────
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.4),
      blurRadius: 12,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> heavyShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.5),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> goldGlow = [
    const BoxShadow(
      color: Color(0x60FFD700),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> blueGlow = [
    const BoxShadow(
      color: Color(0x4042A5F5),
      blurRadius: 16,
      spreadRadius: 1,
    ),
  ];

  // ─── Text Styles ────────────────────────────────────────
  static TextStyle get titleLarge => GoogleFonts.lilitaOne(
    fontSize: 32,
    color: Colors.white,
    letterSpacing: 2,
    shadows: [
      const Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2)),
    ],
  );

  static TextStyle get titleMedium => GoogleFonts.lilitaOne(
    fontSize: 24,
    color: Colors.white,
    letterSpacing: 1.5,
    shadows: [
      const Shadow(color: Colors.black54, blurRadius: 3, offset: Offset(0, 2)),
    ],
  );

  static TextStyle get titleSmall => GoogleFonts.lilitaOne(
    fontSize: 18,
    color: Colors.white,
    letterSpacing: 1,
  );

  static TextStyle get subtitle => GoogleFonts.fredoka(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: const Color(0xFFB0BEC5),
    letterSpacing: 0.5,
  );

  static TextStyle get body => GoogleFonts.fredoka(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: Colors.white,
  );

  static TextStyle get bodySmall => GoogleFonts.fredoka(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: const Color(0xFFB0BEC5),
  );

  static TextStyle get caption => GoogleFonts.fredoka(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF90A4AE),
    letterSpacing: 0.5,
  );

  static TextStyle get buttonText => GoogleFonts.lilitaOne(
    fontSize: 18,
    color: Colors.white,
    letterSpacing: 1.5,
    shadows: [
      const Shadow(color: Colors.black38, blurRadius: 2, offset: Offset(0, 1)),
    ],
  );

  static TextStyle get buttonTextSmall => GoogleFonts.lilitaOne(
    fontSize: 14,
    color: Colors.white,
    letterSpacing: 1,
  );

  static TextStyle get goldText => GoogleFonts.lilitaOne(
    fontSize: 16,
    color: const Color(0xFFFFC700),
  );

  static TextStyle get statNumber => GoogleFonts.lilitaOne(
    fontSize: 28,
    color: Colors.white,
  );

  static TextStyle get statLabel => GoogleFonts.fredoka(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF90A4AE),
    letterSpacing: 0.5,
  );

  // ─── Button Styles ──────────────────────────────────────
  static const double buttonHeight = 56;
  static const double buttonHeightSmall = 44;
  static const double buttonBorderRadius = 16;

  // ─── Card Styles ────────────────────────────────────────
  static const double cardBorderRadius = 16;
  static const double cardBorderRadiusLarge = 20;
  static const double cardPadding = 16;
  static const double cardPaddingSmall = 12;

  // ─── Spacing ────────────────────────────────────────────
  static const double spacingXS = 4;
  static const double spacingS = 8;
  static const double spacingM = 12;
  static const double spacingL = 16;
  static const double spacingXL = 24;
  static const double spacingXXL = 32;
  static const double spacingHuge = 48;

  // ─── Border Radius ──────────────────────────────────────
  static const double radiusS = 8;
  static const double radiusM = 12;
  static const double radiusL = 16;
  static const double radiusXL = 20;
  static const double radiusXXL = 24;
  static const double radiusRound = 100;

  // ─── Board Constants ────────────────────────────────────
  static const double boardCellSize = 52;
  static const double boardPadding = 8;
  static const double boardFrameWidth = 6;

  // ─── Animation Durations ────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animVerySlow = Duration(milliseconds: 800);

  static const String fontFamily = 'Fredoka';

  // ─── MaterialApp Theme ──────────────────────────────────
  static ThemeData get materialTheme => ThemeData(
    useMaterial3: true,
    fontFamily: GoogleFonts.fredoka().fontFamily,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkNavy,
    colorScheme: const ColorScheme.dark(
      primary: royalBlue,
      secondary: gold,
      surface: midNavy,
      error: crimson,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: titleMedium,
    ),
  );
}
