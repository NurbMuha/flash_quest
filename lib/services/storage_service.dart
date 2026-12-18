import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/deck.dart';
import '../models/user_progress.dart';

/// Saves and loads app data on the device (survives "kill app & restart").
///
/// Objects are turned into JSON text with jsonEncode() and stored
/// in SharedPreferences. When loading, jsonDecode() turns them back.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _darkModeKey = 'dark_mode';
  static const String _decksKey = 'decks';
  static const String _progressKey = 'progress';

  // ---------- Theme ----------

  bool loadDarkMode() => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDarkMode) {
    return _prefs.setBool(_darkModeKey, isDarkMode);
  }

  // ---------- Decks (the offline flashcard cache) ----------

  List<Deck> loadDecks() {
    final jsonText = _prefs.getString(_decksKey);
    if (jsonText == null) return [];

    try {
      final decksJson = jsonDecode(jsonText) as List<dynamic>;
      return decksJson
          .map((deckJson) => Deck.fromJson(deckJson as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Saved data is broken: start with an empty library instead of crashing.
      return [];
    }
  }

  Future<void> saveDecks(List<Deck> decks) {
    final decksJson = decks.map((deck) => deck.toJson()).toList();
    return _prefs.setString(_decksKey, jsonEncode(decksJson));
  }

  // ---------- Player progress (XP, streak, achievements) ----------

  UserProgress loadProgress() {
    final jsonText = _prefs.getString(_progressKey);
    if (jsonText == null) return const UserProgress();

    try {
      return UserProgress.fromJson(
        jsonDecode(jsonText) as Map<String, dynamic>,
      );
    } catch (_) {
      return const UserProgress();
    }
  }

  Future<void> saveProgress(UserProgress progress) {
    return _prefs.setString(_progressKey, jsonEncode(progress.toJson()));
  }
}
