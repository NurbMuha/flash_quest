import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/deck_info.dart';
import '../models/flashcard.dart';

/// A friendly error we can show directly on screen.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Talks to the free Trivia API: https://the-trivia-api.com
class TriviaApiService {
  TriviaApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrl = 'https://the-trivia-api.com/v2';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  /// Loads the list of decks (categories) and how many cards each one has.
  Future<List<DeckInfo>> fetchDecks() async {
    final json = await _getJson('/metadata') as Map<String, dynamic>;
    final byCategory = json['byCategory'] as Map<String, dynamic>;

    final decks = byCategory.entries
        .map((entry) => DeckInfo.fromMetadata(entry.key, entry.value))
        .toList();

    decks.sort((a, b) => a.title.compareTo(b.title));
    return decks;
  }

  /// Downloads [limit] random flashcards for one deck.
  Future<List<Flashcard>> fetchCards(String deckId, {int limit = 10}) async {
    final path = '/questions?categories=$deckId&limit=$limit&types=text_choice';
    final json = await _getJson(path) as List<dynamic>;

    return json
        .map((cardJson) => Flashcard.fromJson(cardJson as Map<String, dynamic>))
        .toList();
  }

  /// Sends a GET request and decodes the JSON body.
  /// Every network problem is turned into an [ApiException] with a
  /// human-readable message, so the UI can show it next to a Retry button.
  Future<Object?> _getJson(String path) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl$path'))
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Server error (${response.statusCode}). Please try again.',
        );
      }
      return jsonDecode(response.body);
    } on SocketException {
      throw const ApiException(
        'No internet connection. Check your Wi-Fi and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No internet connection. Check your Wi-Fi and try again.',
      );
    } on TimeoutException {
      throw const ApiException('The server took too long to answer.');
    } on FormatException {
      throw const ApiException('The server sent data we could not read.');
    }
  }
}
