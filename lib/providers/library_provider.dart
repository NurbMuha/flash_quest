import 'package:flutter/material.dart';

import '../models/deck.dart';
import '../models/flashcard.dart';
import '../models/review_grade.dart';
import '../services/storage_service.dart';
import '../services/trivia_api_service.dart';
import '../utils/spaced_repetition.dart';

/// The user's downloaded decks and cards (works offline after download).
///
/// Every change goes through [_saveAndNotify], which:
///  1. saves the decks to disk, and
///  2. calls notifyListeners() so every screen that uses
///     `context.watch<LibraryProvider>()` rebuilds with the new data.
class LibraryProvider extends ChangeNotifier {
  LibraryProvider({
    required StorageService storage,
    required TriviaApiService api,
    required List<Deck> initialDecks,
  }) : _storage = storage,
       _api = api,
       _decks = initialDecks;

  final StorageService _storage;
  final TriviaApiService _api;
  List<Deck> _decks;

  String? _downloadingDeckId;

  /// Last download error, remembered per deck id.
  final Map<String, String> _downloadErrors = {};

  /// Favorites first, then alphabetical order.
  List<Deck> get decks {
    final sorted = [..._decks];
    sorted.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  String? downloadErrorFor(String deckId) => _downloadErrors[deckId];

  bool isDownloading(String deckId) => _downloadingDeckId == deckId;

  /// Total cards to study today across ALL decks.
  /// Shown as a badge on the Library tab.
  int get totalDueCount {
    final now = DateTime.now();
    return _decks.fold(0, (sum, deck) => sum + deck.dueCount(now));
  }

  Deck? deckById(String deckId) {
    for (final deck in _decks) {
      if (deck.id == deckId) return deck;
    }
    return null;
  }

  bool hasDeck(String deckId) => deckById(deckId) != null;

  List<Flashcard> dueCards(String deckId) {
    return deckById(deckId)?.dueCards(DateTime.now()) ?? [];
  }

  /// Downloads 10 new cards from the API and adds them to the deck.
  Future<void> downloadCards(String deckId) async {
    _downloadingDeckId = deckId;
    _downloadErrors.remove(deckId);
    notifyListeners();

    try {
      final newCards = await _api.fetchCards(deckId);
      final oldDeck = deckById(deckId) ?? Deck(id: deckId, cards: const []);

      // Skip cards we already have (the API can repeat questions).
      final existingIds = oldDeck.cards.map((card) => card.id).toSet();
      final uniqueCards = newCards
          .where((card) => !existingIds.contains(card.id))
          .toList();

      _replaceDeck(oldDeck.copyWith(cards: [...oldDeck.cards, ...uniqueCards]));
    } on ApiException catch (error) {
      _downloadErrors[deckId] = error.message;
    }

    _downloadingDeckId = null;
    _saveAndNotify();
  }

  /// Saves the answer for one card and schedules its next review.
  void reviewCard(String deckId, String cardId, ReviewGrade grade) {
    final deck = deckById(deckId);
    if (deck == null) return;

    final updatedCards = deck.cards.map((card) {
      return card.id == cardId ? scheduleReview(card, grade) : card;
    }).toList();

    _replaceDeck(deck.copyWith(cards: updatedCards));
    _saveAndNotify();
  }

  void toggleFavorite(String deckId) {
    final deck = deckById(deckId);
    if (deck == null) return;

    _replaceDeck(deck.copyWith(isFavorite: !deck.isFavorite));
    _saveAndNotify();
  }

  void deleteDeck(String deckId) {
    _decks = _decks.where((deck) => deck.id != deckId).toList();
    _saveAndNotify();
  }

  /// Puts [newDeck] in the list, replacing the old deck with the same id.
  void _replaceDeck(Deck newDeck) {
    final withoutOld = _decks.where((deck) => deck.id != newDeck.id);
    _decks = [...withoutOld, newDeck];
  }

  void _saveAndNotify() {
    _storage.saveDecks(_decks);
    notifyListeners();
  }
}
