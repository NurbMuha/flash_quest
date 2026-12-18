import 'flashcard.dart';

/// A deck the user downloaded into their library.
/// The [id] is the Trivia API category, for example "science".
class Deck {
  const Deck({required this.id, required this.cards, this.isFavorite = false});

  final String id;
  final List<Flashcard> cards;
  final bool isFavorite;

  /// Cards that should be studied right now.
  List<Flashcard> dueCards(DateTime now) {
    return cards.where((card) => card.isDue(now)).toList();
  }

  int dueCount(DateTime now) => dueCards(now).length;

  int get newCount => cards.where((card) => card.isNew).length;

  /// Cards reviewed at least once and not due today count as "learned".
  int learnedCount(DateTime now) {
    return cards.where((card) => !card.isNew && !card.isDue(now)).length;
  }

  factory Deck.fromJson(Map<String, dynamic> json) {
    final cardsJson = json['cards'] as List<dynamic>;
    return Deck(
      id: json['id'] as String,
      isFavorite: json['isFavorite'] as bool? ?? false,
      cards: cardsJson
          .map(
            (cardJson) => Flashcard.fromJson(cardJson as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'isFavorite': isFavorite,
      'cards': cards.map((card) => card.toJson()).toList(),
    };
  }

  Deck copyWith({List<Flashcard>? cards, bool? isFavorite}) {
    return Deck(
      id: id,
      cards: cards ?? this.cards,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
