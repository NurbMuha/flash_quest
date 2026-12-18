/// One flashcard: a question on the front and an answer on the back.
///
/// The class is immutable (every field is `final`). To change a card we
/// create a NEW card with [copyWith]. This makes state changes easy to
/// follow: the provider replaces the old card and calls notifyListeners().
class Flashcard {
  const Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    required this.difficulty,
    required this.tags,
    required this.dueDate,
    this.hint,
    this.explanation,
    this.intervalDays = 0,
    this.ease = defaultEase,
    this.reviewCount = 0,
  });

  /// Anki starts every card with an "ease" of 250%.
  static const double defaultEase = 2.5;

  final String id;
  final String question;
  final String answer;
  final String? hint;
  final String? explanation;

  /// "easy", "medium" or "hard" (comes from the API).
  final String difficulty;
  final List<String> tags;

  // ---- Spaced repetition fields ----

  /// How many days we wait before showing this card again.
  final int intervalDays;

  /// How "easy" this card is for the user. Bigger ease = longer intervals.
  final double ease;

  /// The moment this card should be studied again.
  final DateTime dueDate;

  /// How many times the user has reviewed this card.
  final int reviewCount;

  bool get isNew => reviewCount == 0;

  bool isDue(DateTime now) => !dueDate.isAfter(now);

  /// Builds a card from JSON.
  ///
  /// The same factory reads BOTH formats:
  ///  * a fresh question from the Trivia API (no spaced repetition fields yet)
  ///  * a card we saved to disk earlier (with spaced repetition fields)
  factory Flashcard.fromJson(Map<String, dynamic> json) {
    final questionJson = json['question'] as Map<String, dynamic>;
    final tagsJson = json['tags'] as List<dynamic>? ?? [];
    final dueDateText = json['dueDate'] as String?;

    return Flashcard(
      id: json['id'] as String,
      question: questionJson['text'] as String,
      answer: json['correctAnswer'] as String,
      hint: json['hint'] as String?,
      explanation: json['explanation'] as String?,
      difficulty: json['difficulty'] as String? ?? 'medium',
      tags: tagsJson.map((tag) => tag.toString()).toList(),
      dueDate: dueDateText == null
          ? DateTime.now()
          : DateTime.parse(dueDateText),
      // `as num` accepts both 2 (int) and 2.5 (double) from JSON,
      // then .toInt() / .toDouble() gives us the exact type we need.
      // A plain `as double` would CRASH if the JSON contained 2 instead of 2.0.
      intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 0,
      ease: (json['ease'] as num?)?.toDouble() ?? defaultEase,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// Converts the card to JSON so it can be saved to disk.
  /// We keep the same shape as the API so [Flashcard.fromJson] can read it.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': {'text': question},
      'correctAnswer': answer,
      'hint': hint,
      'explanation': explanation,
      'difficulty': difficulty,
      'tags': tags,
      'intervalDays': intervalDays,
      'ease': ease,
      'dueDate': dueDate.toIso8601String(),
      'reviewCount': reviewCount,
    };
  }

  /// Returns a copy of this card with some fields changed.
  Flashcard copyWith({
    int? intervalDays,
    double? ease,
    DateTime? dueDate,
    int? reviewCount,
  }) {
    return Flashcard(
      id: id,
      question: question,
      answer: answer,
      hint: hint,
      explanation: explanation,
      difficulty: difficulty,
      tags: tags,
      intervalDays: intervalDays ?? this.intervalDays,
      ease: ease ?? this.ease,
      dueDate: dueDate ?? this.dueDate,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
}
