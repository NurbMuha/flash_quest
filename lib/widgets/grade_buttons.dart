import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../models/review_grade.dart';
import '../utils/spaced_repetition.dart';

/// The 4 Anki answer buttons: Again / Hard / Good / Easy.
/// Each button shows when the card will come back and the XP it gives.
class GradeButtons extends StatelessWidget {
  const GradeButtons({super.key, required this.card, required this.onGrade});

  final Flashcard card;
  final ValueChanged<ReviewGrade> onGrade;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final grade in ReviewGrade.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilledButton(
                onPressed: () => onGrade(grade),
                style: FilledButton.styleFrom(
                  backgroundColor: grade.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                // FittedBox shrinks the text on tiny screens
                // instead of causing an overflow.
                child: FittedBox(
                  child: Column(
                    children: [
                      Text(
                        grade.label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${nextIntervalLabel(card, grade)} · +${grade.xp}XP',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
