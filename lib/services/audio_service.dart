import 'package:chess2/services/save_service.dart';

/// Stub audio service with hooks for future sound effects.
///
/// Singleton – access via [AudioService.instance].
/// All play methods are currently no-ops but provide a consistent API
/// for when audio assets are integrated later.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  /// Whether sound effects are currently enabled.
  bool get isSoundEnabled {
    if (!SaveService.instance.isInitialized) return true;
    return SaveService.instance.getSoundEnabled();
  }

  /// Plays the piece-move sound effect.
  void playMove() {
    if (!isSoundEnabled) return;
    // TODO: implement with audioplayers or flame_audio
  }

  /// Plays the piece-capture sound effect.
  void playCapture() {
    if (!isSoundEnabled) return;
    // TODO: implement
  }

  /// Plays the victory jingle.
  void playWin() {
    if (!isSoundEnabled) return;
    // TODO: implement
  }

  /// Plays the defeat jingle.
  void playLose() {
    if (!isSoundEnabled) return;
    // TODO: implement
  }

  /// Plays a short tap feedback for buttons.
  void playButtonTap() {
    if (!isSoundEnabled) return;
    // TODO: implement
  }

  /// Plays the piece-placement sound during setup.
  void playPlacement() {
    if (!isSoundEnabled) return;
    // TODO: implement
  }

  /// Plays the match-found notification sound.
  void playMatchFound() {
    if (!isSoundEnabled) return;
    // TODO: implement
  }
}
