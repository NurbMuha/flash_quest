import 'package:flash_quest/models/review_grade.dart';
import 'package:flash_quest/models/user_progress.dart';
import 'package:flash_quest/providers/progress_provider.dart';
import 'package:flash_quest/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService(await SharedPreferences.getInstance());
  });

  test('a review gives XP, starts a streak and unlocks "First Steps"', () {
    final progress = ProgressProvider(
      storage: storage,
      initialProgress: const UserProgress(),
    );

    final unlocked = progress.recordReview(ReviewGrade.good);

    expect(progress.xp, ReviewGrade.good.xp);
    expect(progress.reviewsToday, 1);
    expect(progress.currentStreak, 1);
    expect(unlocked.map((a) => a.id), contains('first_review'));
  });

  test('100 XP means level 2', () {
    final progress = ProgressProvider(
      storage: storage,
      initialProgress: const UserProgress(xp: 100),
    );
    expect(progress.level, 2);
    expect(progress.xpInCurrentLevel, 0);
  });

  test('progress is saved to disk and survives a restart', () {
    ProgressProvider(
      storage: storage,
      initialProgress: const UserProgress(),
    ).recordReview(ReviewGrade.easy);

    // "Restart": load again from the same storage.
    final restored = storage.loadProgress();
    expect(restored.xp, ReviewGrade.easy.xp);
    expect(restored.totalReviews, 1);
  });

  test('studying yesterday and today continues the streak', () {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final progress = ProgressProvider(
      storage: storage,
      initialProgress: UserProgress(streakDays: 4, lastStudyDate: yesterday),
    );

    progress.recordReview(ReviewGrade.good);

    expect(progress.currentStreak, 5);
  });
}
