import 'dart:async';

import 'package:flutter/material.dart';

import '../models/deck_info.dart';
import '../services/trivia_api_service.dart';

/// The 3 states of a network request.
enum LoadState { loading, success, error }

/// Loads the decks shown on the Discover screen and filters them by search.
class DiscoverProvider extends ChangeNotifier {
  DiscoverProvider({required TriviaApiService api}) : _api = api;

  final TriviaApiService _api;

  LoadState _state = LoadState.loading;
  String _errorMessage = '';
  List<DeckInfo> _allDecks = [];
  String _searchQuery = '';
  Timer? _debounceTimer;

  LoadState get state => _state;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Decks whose title matches the search text.
  List<DeckInfo> get visibleDecks {
    if (_searchQuery.isEmpty) return _allDecks;
    final query = _searchQuery.toLowerCase();
    return _allDecks
        .where((deck) => deck.title.toLowerCase().contains(query))
        .toList();
  }

  /// Loading -> Success, or Loading -> Error.
  /// Also used by the Retry button and by pull-to-refresh.
  Future<void> loadDecks() async {
    _state = LoadState.loading;
    notifyListeners();

    try {
      _allDecks = await _api.fetchDecks();
      _state = LoadState.success;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _state = LoadState.error;
    }
    notifyListeners();
  }

  /// Debounce: wait until the user STOPS typing for 400 ms,
  /// then filter once, instead of filtering on every key press.
  void onSearchChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _searchQuery = text.trim();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
