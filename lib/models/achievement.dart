import 'package:flutter/material.dart';

/// What an achievement is measured by.
enum AchievementGoal { totalReviews, level, streak, reviewsToday }

/// A badge the user unlocks by reaching a [target] in some [goal].
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.goal,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final AchievementGoal goal;
  final int target;
}

/// The full list of badges in the game.
const List<Achievement> allAchievements = [
  Achievement(
    id: 'first_review',
    title: 'First Steps',
    description: 'Review your first card',
    icon: Icons.flag,
    goal: AchievementGoal.totalReviews,
    target: 1,
  ),
  Achievement(
    id: 'reviews_50',
    title: 'Brain Builder',
    description: 'Review 50 cards',
    icon: Icons.psychology,
    goal: AchievementGoal.totalReviews,
    target: 50,
  ),
  Achievement(
    id: 'reviews_200',
    title: 'Memory Master',
    description: 'Review 200 cards',
    icon: Icons.workspace_premium,
    goal: AchievementGoal.totalReviews,
    target: 200,
  ),
  Achievement(
    id: 'daily_goal',
    title: 'Goal Crusher',
    description: 'Finish your daily goal',
    icon: Icons.track_changes,
    goal: AchievementGoal.reviewsToday,
    target: 20,
  ),
  Achievement(
    id: 'streak_3',
    title: 'On Fire',
    description: 'Study 3 days in a row',
    icon: Icons.local_fire_department,
    goal: AchievementGoal.streak,
    target: 3,
  ),
  Achievement(
    id: 'streak_7',
    title: 'Week Warrior',
    description: 'Study 7 days in a row',
    icon: Icons.bolt,
    goal: AchievementGoal.streak,
    target: 7,
  ),
  Achievement(
    id: 'level_3',
    title: 'Rising Star',
    description: 'Reach level 3',
    icon: Icons.star,
    goal: AchievementGoal.level,
    target: 3,
  ),
  Achievement(
    id: 'level_10',
    title: 'Scholar',
    description: 'Reach level 10',
    icon: Icons.school,
    goal: AchievementGoal.level,
    target: 10,
  ),
];
