import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../models/review_grade.dart';
import '../models/user_progress.dart';
import '../services/storage_service.dart';

/// The gamification layer: XP, levels, daily goal, streak and achievements.
class ProgressProvider extends ChangeNotifier {
  ProgressProvider({
    required StorageService storage,
    required UserProgress initialProgress,
  }) : _storage = storage,
       _progress = initialProgress;

  static const int xpPerLevel = 100;
  static const int dailyGoal = 20;
  static const int dailyGoalBonusXp = 50;

  final StorageService _storage;
  UserProgress _progress;

  // ---------- Values the UI reads ----------

  int get xp => _progress.xp;
  int get totalReviews => _progress.totalReviews;
  int get bestStreak => _progress.bestStreak;

  /// Level 1 at 0 XP, level 2 at 100 XP, level 3 at 200 XP...
  int get level => xp ~/ xpPerLevel + 1;

  /// XP earned inside the current level (0..99).
  int get xpInCurrentLevel => xp % xpPerLevel;

  /// Cards reviewed today. Resets to 0 on a new day.
  int get reviewsToday {
    return _progress.lastStudyDate == _today()
        ? _progress.reviewsOnLastStudyDate
        : 0;
  }

  /// The streak only counts if the user studied today or yesterday.
  int get currentStreak {
    final lastDate = _progress.lastStudyDate;
    if (lastDate == _today() || lastDate == _yesterday()) {
      return _progress.streakDays;
    }
    return 0;
  }

  bool isUnlocked(Achievement achievement) {
    return _progress.unlockedAchievementIds.contains(achievement.id);
  }

  // ---------- Actions ----------

  /// Called after every answered card.
  /// Returns the achievements that were unlocked by THIS review,
  /// so the Study screen can celebrate them.
  List<Achievement> recordReview(ReviewGrade grade) {
    final today = _today();
    final studiedToday = _progress.lastStudyDate == today;

    // Streak: +1 if the last study day was yesterday, reset if older.
    var streak = _progress.streakDays;
    if (!studiedToday) {
      streak = _progress.lastStudyDate == _yesterday() ? streak + 1 : 1;
    }

    final newReviewsToday = reviewsToday + 1;
    var earnedXp = grade.xp;
    if (newReviewsToday == dailyGoal) earnedXp += dailyGoalBonusXp;

    _progress = _progress.copyWith(
      xp: xp + earnedXp,
      totalReviews: totalReviews + 1,
      streakDays: streak,
      bestStreak: streak > bestStreak ? streak : bestStreak,
      lastStudyDate: today,
      reviewsOnLastStudyDate: newReviewsToday,
    );

    final newlyUnlocked = _unlockNewAchievements();

    _storage.saveProgress(_progress);
    notifyListeners();
    return newlyUnlocked;
  }

  // ---------- Helpers ----------

  List<Achievement> _unlockNewAchievements() {
    final newlyUnlocked = allAchievements.where((achievement) {
      final reached = _currentValue(achievement.goal) >= achievement.target;
      return reached && !isUnlocked(achievement);
    }).toList();

    if (newlyUnlocked.isNotEmpty) {
      _progress = _progress.copyWith(
        unlockedAchievementIds: {
          ..._progress.unlockedAchievementIds,
          ...newlyUnlocked.map((achievement) => achievement.id),
        },
      );
    }
    return newlyUnlocked;
  }

  int _currentValue(AchievementGoal goal) {
    switch (goal) {
      case AchievementGoal.totalReviews:
        return totalReviews;
      case AchievementGoal.level:
        return level;
      case AchievementGoal.streak:
        return currentStreak;
      case AchievementGoal.reviewsToday:
        return reviewsToday;
    }
  }

  /// Today's date without the time, e.g. 2026-12-18 00:00.
  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime _yesterday() {
    final today = _today();
    return DateTime(today.year, today.month, today.day - 1);
  }
}
