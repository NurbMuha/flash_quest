/// Everything we know about the player's progress: XP, streak, reviews.
/// Saved to disk as JSON, so it survives an app restart.
class UserProgress {
  const UserProgress({
    this.xp = 0,
    this.totalReviews = 0,
    this.streakDays = 0,
    this.bestStreak = 0,
    this.lastStudyDate,
    this.reviewsOnLastStudyDate = 0,
    this.unlockedAchievementIds = const {},
  });

  final int xp;
  final int totalReviews;
  final int streakDays;
  final int bestStreak;

  /// The last calendar day (no time) on which the user studied.
  final DateTime? lastStudyDate;

  /// How many cards were reviewed on [lastStudyDate].
  final int reviewsOnLastStudyDate;

  final Set<String> unlockedAchievementIds;

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final lastDateText = json['lastStudyDate'] as String?;
    final achievementsJson = json['unlockedAchievementIds'] as List<dynamic>?;

    return UserProgress(
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      lastStudyDate: lastDateText == null ? null : DateTime.parse(lastDateText),
      reviewsOnLastStudyDate:
          (json['reviewsOnLastStudyDate'] as num?)?.toInt() ?? 0,
      unlockedAchievementIds:
          achievementsJson?.map((id) => id.toString()).toSet() ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'xp': xp,
      'totalReviews': totalReviews,
      'streakDays': streakDays,
      'bestStreak': bestStreak,
      'lastStudyDate': lastStudyDate?.toIso8601String(),
      'reviewsOnLastStudyDate': reviewsOnLastStudyDate,
      'unlockedAchievementIds': unlockedAchievementIds.toList(),
    };
  }

  UserProgress copyWith({
    int? xp,
    int? totalReviews,
    int? streakDays,
    int? bestStreak,
    DateTime? lastStudyDate,
    int? reviewsOnLastStudyDate,
    Set<String>? unlockedAchievementIds,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      totalReviews: totalReviews ?? this.totalReviews,
      streakDays: streakDays ?? this.streakDays,
      bestStreak: bestStreak ?? this.bestStreak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      reviewsOnLastStudyDate:
          reviewsOnLastStudyDate ?? this.reviewsOnLastStudyDate,
      unlockedAchievementIds:
          unlockedAchievementIds ?? this.unlockedAchievementIds,
    );
  }
}
