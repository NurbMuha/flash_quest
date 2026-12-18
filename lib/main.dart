import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/discover_provider.dart';
import 'providers/library_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/theme_provider.dart';
import 'services/storage_service.dart';
import 'services/trivia_api_service.dart';

Future<void> main() async {
  // Needed because we use plugins (SharedPreferences) before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load everything saved on disk BEFORE the first frame.
  //    This is why the theme and decks are still there after
  //    "kill app & restart".
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final isDarkMode = storage.loadDarkMode();
  final savedDecks = storage.loadDecks();
  final savedProgress = storage.loadProgress();

  final api = TriviaApiService();

  // 2. Put the providers ABOVE the app, so every screen can reach them.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              ThemeProvider(storage: storage, isDarkMode: isDarkMode),
        ),
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(
            storage: storage,
            api: api,
            initialDecks: savedDecks,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProgressProvider(
            storage: storage,
            initialProgress: savedProgress,
          ),
        ),
        ChangeNotifierProvider(
          // `..loadDecks()` starts the first API request right away.
          create: (_) => DiscoverProvider(api: api)..loadDecks(),
        ),
      ],
      child: const FlashQuestApp(),
    ),
  );
}
