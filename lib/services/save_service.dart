import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chess2/game/piece_type.dart';
import 'package:chess2/game/board_position.dart';
import 'package:chess2/game/army.dart';

/// Persists player profile data and app settings using SharedPreferences.
///
/// Singleton – access via [SaveService.instance].
/// Must call [init] before first use (typically in splash screen).
class SaveService {
  SaveService._();
  static final SaveService instance = SaveService._();

  static const String _keyPlayerName = 'playerName';
  static const String _keyRating = 'rating';
  static const String _keyWins = 'wins';
  static const String _keyLosses = 'losses';
  static const String _keyTotalMatches = 'totalMatches';
  static const String _keyGold = 'gold';
  static const String _keyGems = 'gems';
  static const String _keySoundEnabled = 'soundEnabled';
  static const String _keyAnimationsEnabled = 'animationsEnabled';
  static const String _keyShowCoordinates = 'showCoordinates';
  static const String _keySavedArmy = 'savedArmy';
  static const String _keySavedPlacement = 'savedPlacement';

  late SharedPreferences _prefs;
  bool _initialized = false;

  /// Whether the service has been initialized.
  bool get isInitialized => _initialized;

  /// Initializes SharedPreferences. Safe to call multiple times.
  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // ─── Player Name ─────────────────────────────────────────

  String getPlayerName() => _prefs.getString(_keyPlayerName) ?? 'Oyuncu';

  Future<void> setPlayerName(String name) async {
    await _prefs.setString(_keyPlayerName, name);
  }

  // ─── Rating ──────────────────────────────────────────────

  int getRating() => _prefs.getInt(_keyRating) ?? 1000;

  Future<void> setRating(int rating) async {
    await _prefs.setInt(_keyRating, rating);
  }

  // ─── Wins ────────────────────────────────────────────────

  int getWins() => _prefs.getInt(_keyWins) ?? 0;

  Future<void> setWins(int wins) async {
    await _prefs.setInt(_keyWins, wins);
  }

  Future<void> incrementWins() async {
    await setWins(getWins() + 1);
    await _incrementTotalMatches();
  }

  // ─── Losses ──────────────────────────────────────────────

  int getLosses() => _prefs.getInt(_keyLosses) ?? 0;

  Future<void> setLosses(int losses) async {
    await _prefs.setInt(_keyLosses, losses);
  }

  Future<void> incrementLosses() async {
    await setLosses(getLosses() + 1);
    await _incrementTotalMatches();
  }

  // ─── Total Matches ───────────────────────────────────────

  int getTotalMatches() => _prefs.getInt(_keyTotalMatches) ?? 0;

  Future<void> _incrementTotalMatches() async {
    await _prefs.setInt(_keyTotalMatches, getTotalMatches() + 1);
  }

  // ─── Currencies ──────────────────────────────────────────

  int getGold() => _prefs.getInt(_keyGold) ?? 1000;

  Future<void> setGold(int amount) async {
    await _prefs.setInt(_keyGold, amount);
  }

  int getGems() => _prefs.getInt(_keyGems) ?? 100;

  Future<void> setGems(int amount) async {
    await _prefs.setInt(_keyGems, amount);
  }

  // ─── Deck / Army Saving ──────────────────────────────────

  Future<void> setSavedArmy(Army army, Map<BoardPosition, PieceType> placement) async {
    final armyMap = army.pieces.map((key, value) => MapEntry(key.name, value));
    await _prefs.setString(_keySavedArmy, jsonEncode(armyMap));
    
    final placementMap = placement.map((key, value) => MapEntry('${key.row},${key.col}', value.name));
    await _prefs.setString(_keySavedPlacement, jsonEncode(placementMap));
  }

  Army? getSavedArmy() {
    final str = _prefs.getString(_keySavedArmy);
    if (str == null) return null;
    try {
      final map = jsonDecode(str) as Map<String, dynamic>;
      final pieces = <PieceType, int>{};
      for (final type in PieceType.values) {
        if (map.containsKey(type.name)) {
          pieces[type] = map[type.name] as int;
        }
      }
      return Army(name: 'Kayıtlı Deste', pieces: pieces);
    } catch (e) {
      return null;
    }
  }

  Map<BoardPosition, PieceType>? getSavedPlacement() {
    final str = _prefs.getString(_keySavedPlacement);
    if (str == null) return null;
    try {
      final map = jsonDecode(str) as Map<String, dynamic>;
      final placement = <BoardPosition, PieceType>{};
      for (final entry in map.entries) {
        final parts = entry.key.split(',');
        final r = int.parse(parts[0]);
        final c = int.parse(parts[1]);
        final type = PieceType.values.firstWhere((e) => e.name == entry.value);
        placement[BoardPosition(r, c)] = type;
      }
      return placement;
    } catch (e) {
      return null;
    }
  }

  // ─── Settings ────────────────────────────────────────────

  bool getSoundEnabled() => _prefs.getBool(_keySoundEnabled) ?? true;
  bool getAnimationsEnabled() =>
      _prefs.getBool(_keyAnimationsEnabled) ?? true;
  bool getShowCoordinates() =>
      _prefs.getBool(_keyShowCoordinates) ?? false;

  /// Returns all settings as a map.
  Map<String, bool> getSettings() => {
        'soundEnabled': getSoundEnabled(),
        'animationsEnabled': getAnimationsEnabled(),
        'showCoordinates': getShowCoordinates(),
      };

  /// Sets individual settings by key.
  Future<void> setSettings({
    bool? soundEnabled,
    bool? animationsEnabled,
    bool? showCoordinates,
  }) async {
    if (soundEnabled != null) {
      await _prefs.setBool(_keySoundEnabled, soundEnabled);
    }
    if (animationsEnabled != null) {
      await _prefs.setBool(_keyAnimationsEnabled, animationsEnabled);
    }
    if (showCoordinates != null) {
      await _prefs.setBool(_keyShowCoordinates, showCoordinates);
    }
  }

  // ─── Reset ───────────────────────────────────────────────

  /// Clears all saved data and restores defaults.
  Future<void> resetAll() async {
    await _prefs.clear();
  }
}
