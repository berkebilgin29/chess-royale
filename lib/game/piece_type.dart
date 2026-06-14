/// Defines the types of chess pieces available in chess2.
///
/// Each piece type has an associated cost, max count, display name,
/// Unicode symbol, and role description text (in Turkish).
enum PieceType {
  pawn,
  knight,
  bishop,
  rook,
  queen,
  king;

  /// Draft cost of this piece type.
  /// King is free (cost = 0) and is always included in every army.
  int get cost {
    switch (this) {
      case PieceType.pawn:
        return 1;
      case PieceType.knight:
        return 3;
      case PieceType.bishop:
        return 3;
      case PieceType.rook:
        return 5;
      case PieceType.queen:
        return 9;
      case PieceType.king:
        return 0;
    }
  }

  /// Maximum number of this piece type allowed in a single army.
  int get maxCount {
    switch (this) {
      case PieceType.pawn:
        return 11;
      case PieceType.knight:
        return 4;
      case PieceType.bishop:
        return 4;
      case PieceType.rook:
        return 3;
      case PieceType.queen:
        return 2;
      case PieceType.king:
        return 1;
    }
  }

  /// Turkish display name for UI.
  String get displayName {
    switch (this) {
      case PieceType.pawn:
        return 'Piyon';
      case PieceType.knight:
        return 'At';
      case PieceType.bishop:
        return 'Fil';
      case PieceType.rook:
        return 'Kale';
      case PieceType.queen:
        return 'Vezir';
      case PieceType.king:
        return 'Şah';
    }
  }

  /// Unicode chess symbol (white piece variants).
  String get symbol {
    switch (this) {
      case PieceType.pawn:
        return '♟';
      case PieceType.knight:
        return '♞';
      case PieceType.bishop:
        return '♝';
      case PieceType.rook:
        return '♜';
      case PieceType.queen:
        return '♛';
      case PieceType.king:
        return '♚';
    }
  }

  /// Short Turkish role description for draft/info screens.
  String get roleText {
    switch (this) {
      case PieceType.pawn:
        return 'Ucuz ön saf';
      case PieceType.knight:
        return 'Taşları atlar';
      case PieceType.bishop:
        return 'Çapraz kontrol';
      case PieceType.rook:
        return 'Düz güç';
      case PieceType.queen:
        return 'Yüksek tehdit';
      case PieceType.king:
        return 'Korunmalı';
    }
  }

  /// All piece types that can be drafted (everything except King).
  static const List<PieceType> draftable = [
    PieceType.pawn,
    PieceType.knight,
    PieceType.bishop,
    PieceType.rook,
    PieceType.queen,
  ];
}
