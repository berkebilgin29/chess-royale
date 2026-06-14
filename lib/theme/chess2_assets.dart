/// Asset path constants for chess2.
///
/// All asset paths are centralized here so designers can replace
/// placeholder assets by updating paths or dropping in new files.
class Chess2Assets {
  Chess2Assets._();

  // ─── Base Paths ─────────────────────────────────────────
  static const String _images = 'assets/images';
  static const String _backgrounds = '$_images/backgrounds';
  static const String _pieces = '$_images/pieces';
  static const String _board = '$_images/board';
  static const String _avatars = '$_images/avatars';
  static const String _effects = '$_images/effects';
  static const String _logo = '$_images/logo';
  static const String _audio = 'assets/audio';

  // ─── Logo ───────────────────────────────────────────────
  static const String logo = '$_logo/chess2_logo.png';

  // ─── Backgrounds ────────────────────────────────────────
  static const String bgMainMenu = '$_backgrounds/chess2_bg_main_menu.png';
  static const String bgGame = '$_backgrounds/chess2_bg_game.png';

  // ─── Board ──────────────────────────────────────────────
  static const String boardFrame = '$_board/chess2_board_frame.png';
  static const String tileLight = '$_board/chess2_tile_light.png';
  static const String tileDark = '$_board/chess2_tile_dark.png';
  static const String highlightMove = '$_board/chess2_highlight_move.png';
  static const String highlightAttack = '$_board/chess2_highlight_attack.png';
  static const String highlightPlacement = '$_board/chess2_highlight_placement.png';

  // ─── Player Pieces ──────────────────────────────────────
  static const String pieceHidden = '$_pieces/chess2_piece_hidden.png';
  static const String pieceKingPlayer = '$_pieces/chess2_piece_king_player.png';
  static const String pieceQueenPlayer = '$_pieces/chess2_piece_queen_player.png';
  static const String pieceRookPlayer = '$_pieces/chess2_piece_rook_player.png';
  static const String pieceBishopPlayer = '$_pieces/chess2_piece_bishop_player.png';
  static const String pieceKnightPlayer = '$_pieces/chess2_piece_knight_player.png';
  static const String piecePawnPlayer = '$_pieces/chess2_piece_pawn_player.png';

  // ─── Opponent Pieces ────────────────────────────────────
  static const String pieceKingOpponent = '$_pieces/chess2_piece_king_opponent.png';
  static const String pieceQueenOpponent = '$_pieces/chess2_piece_queen_opponent.png';
  static const String pieceRookOpponent = '$_pieces/chess2_piece_rook_opponent.png';
  static const String pieceBishopOpponent = '$_pieces/chess2_piece_bishop_opponent.png';
  static const String pieceKnightOpponent = '$_pieces/chess2_piece_knight_opponent.png';
  static const String piecePawnOpponent = '$_pieces/chess2_piece_pawn_opponent.png';

  // ─── Avatars ────────────────────────────────────────────
  static const String avatar01 = '$_avatars/chess2_avatar_01.png';
  static const String avatar02 = '$_avatars/chess2_avatar_02.png';

  // ─── Result ─────────────────────────────────────────────
  static const String resultWin = '$_effects/chess2_result_win.png';
  static const String resultLose = '$_effects/chess2_result_lose.png';

  // ─── Audio (future) ─────────────────────────────────────
  static const String audioMove = '$_audio/move.mp3';
  static const String audioCapture = '$_audio/capture.mp3';
  static const String audioWin = '$_audio/win.mp3';
  static const String audioLose = '$_audio/lose.mp3';
  static const String audioButtonTap = '$_audio/button_tap.mp3';
  static const String audioPlacement = '$_audio/placement.mp3';
  static const String audioMatchFound = '$_audio/match_found.mp3';

  /// Unicode chess symbols for rendering pieces without images
  static const Map<String, String> pieceSymbols = {
    'king_player': '♔',
    'queen_player': '♕',
    'rook_player': '♖',
    'bishop_player': '♗',
    'knight_player': '♘',
    'pawn_player': '♙',
    'king_opponent': '♚',
    'queen_opponent': '♛',
    'rook_opponent': '♜',
    'bishop_opponent': '♝',
    'knight_opponent': '♞',
    'pawn_opponent': '♟',
  };
}
