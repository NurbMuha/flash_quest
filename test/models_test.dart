import 'package:flash_quest/models/flashcard.dart';
import 'package:flash_quest/models/review_grade.dart';
import 'package:flash_quest/utils/spaced_repetition.dart';
import 'package:flutter_test/flutter_test.dart';

/// A question exactly as the Trivia API sends it.
final Map<String, dynamic> apiJson = {
  'id': 'q1',
  'category': 'science',
  'correctAnswer': 'Anemia',
  'question': {'text': 'Which disease is linked to low B12?'},
  'difficulty': 'medium',
  'tags': ['science:medicine'],
};

void main() {
  group('Flashcard.fromJson', () {
    test('reads a fresh card from the API with default SRS values', () {
      final card = Flashcard.fromJson(apiJson);

      expect(card.question, 'Which disease is linked to low B12?');
      expect(card.answer, 'Anemia');
      expect(card.isNew, isTrue);
      expect(card.ease, Flashcard.defaultEase);
    });

    test('does not crash when a double field arrives as an int', () {
      // 3 instead of 3.0 - `as double` would throw, `as num` does not.
      final card = Flashcard.fromJson({...apiJson, 'ease': 3});
      expect(card.ease, 3.0);
    });

    test('toJson -> fromJson keeps all data (offline cache)', () {
      final original = Flashcard.fromJson(apiJson)
          .copyWith(intervalDays: 6, ease: 2.2, reviewCount: 3);
      final restored = Flashcard.fromJson(original.toJson());

      expect(restored.intervalDays, 6);
      expect(restored.ease, 2.2);
      expect(restored.reviewCount, 3);
      expect(restored.dueDate, original.dueDate);
    });
  });

  group('scheduleReview (spaced repetition)', () {
    final now = DateTime(2026, 1, 1);
    final newCard = Flashcard.fromJson(apiJson);

    test('Again shows the card again right away and lowers ease', () {
      final card = scheduleReview(newCard, ReviewGrade.again, now: now);
      expect(card.intervalDays, 0);
      expect(card.ease, lessThan(Flashcard.defaultEase));
      expect(card.isDue(now), isTrue);
    });

    test('Good on a new card waits 1 day', () {
      final card = scheduleReview(newCard, ReviewGrade.good, now: now);
      expect(card.intervalDays, 1);
      expect(card.dueDate, DateTime(2026, 1, 2));
    });

    test('intervals grow when the user keeps answering Good', () {
      var card = newCard;
      for (var i = 0; i < 3; i++) {
        card = scheduleReview(card, ReviewGrade.good, now: now);
      }
      expect(card.intervalDays, greaterThan(5));
      expect(card.reviewCount, 3);
    });

    test('Easy jumps further than Good', () {
      final good = scheduleReview(newCard, ReviewGrade.good, now: now);
      final easy = scheduleReview(newCard, ReviewGrade.easy, now: now);
      expect(easy.intervalDays, greaterThan(good.intervalDays));
    });
  });
}
