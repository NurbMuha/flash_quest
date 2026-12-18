import 'package:flutter/material.dart';

/// The 4 answer buttons from Anki.
/// Each grade gives a different amount of XP (gamification!).
enum ReviewGrade {
  again(label: 'Again', xp: 2, color: Colors.red),
  hard(label: 'Hard', xp: 5, color: Colors.orange),
  good(label: 'Good', xp: 10, color: Colors.green),
  easy(label: 'Easy', xp: 15, color: Colors.blue);

  const ReviewGrade({
    required this.label,
    required this.xp,
    required this.color,
  });

  final String label;
  final int xp;
  final Color color;
}
