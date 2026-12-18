import 'package:flutter/material.dart';

import '../models/achievement.dart';

/// One achievement: colored when unlocked, grey when still locked.
class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.achievement,
    required this.isUnlocked,
  });

  final Achievement achievement;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: achievement.description,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isUnlocked
                    ? Colors.amber
                    : colors.surfaceContainerHighest,
                child: Icon(
                  isUnlocked ? achievement.icon : Icons.lock,
                  color: isUnlocked ? Colors.white : colors.outline,
                ),
              ),
              const SizedBox(height: 8),
              // Flexible: if the user has a huge system font, the text
              // shrinks into the free space instead of overflowing.
              Flexible(
                child: Text(
                  achievement.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: isUnlocked ? null : colors.outline),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
