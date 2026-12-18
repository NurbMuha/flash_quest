import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Keeps track of Light / Dark mode and saves the choice to disk.
class ThemeProvider extends ChangeNotifier {
  /// [isDarkMode] is read from disk in main() BEFORE runApp(),
  /// so the very first frame already has the right colors.
  ThemeProvider({required StorageService storage, required bool isDarkMode})
    : _storage = storage,
      _isDarkMode = isDarkMode;

  final StorageService _storage;
  bool _isDarkMode;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _storage.saveDarkMode(_isDarkMode);
    notifyListeners(); // tells every context.watch<ThemeProvider>() to rebuild
  }
}
