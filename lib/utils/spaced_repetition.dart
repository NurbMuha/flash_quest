import 'dart:math';

import '../models/flashcard.dart';
import '../models/review_grade.dart';

/// A simplified version of Anki's SM-2 algorithm.
///
/// Idea: cards you know well are shown LESS often, cards you forget are
/// shown MORE often. After each answer we calculate a new interval (days
/// until the next review) and a new ease (how fast the interval grows).
Flashcard scheduleReview(Flashcard card, ReviewGrade grade, {DateTime? now}) {
  final reviewTime = now ?? DateTime.now();
  var ease = card.ease;
  int interval;

  switch (grade) {
    case ReviewGrade.again:
      // Forgot it: show it again right away and make it "harder".
      interval = 0;
      ease -= 0.2;
    case ReviewGrade.hard:
      // Barely remembered: grow the interval just a little.
      interval = max(1, (card.intervalDays * 1.2).round());
      ease -= 0.15;
    case ReviewGrade.good:
      // Remembered: grow the interval by the ease factor.
      interval = card.intervalDays == 0
          ? 1
          : (card.intervalDays * ease).round();
    case ReviewGrade.easy:
      // Too easy: jump far ahead and make the card "easier".
      interval = card.intervalDays == 0
          ? 4
          : (card.intervalDays * ease * 1.3).round();
      ease += 0.15;
  }

  // Keep ease in a sane range, like Anki does (130% .. 300%).
  ease = ease.clamp(1.3, 3.0);

  return card.copyWith(
    intervalDays: interval,
    ease: ease,
    dueDate: reviewTime.add(Duration(days: interval)),
    reviewCount: card.reviewCount + 1,
  );
}

/// Text shown under each answer button, for example "1d" or "now".
String nextIntervalLabel(Flashcard card, ReviewGrade grade) {
  final days = scheduleReview(card, grade).intervalDays;
  if (days == 0) return 'now';
  if (days < 30) return '${days}d';
  return '${(days / 30).round()}mo';
}
