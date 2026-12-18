import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/progress_provider.dart';

/// Shows the player's level, XP bar and streak.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          // Fixed dark colors, so the white text is readable in both themes.
          colors: [Colors.indigo, Colors.purple.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Text(
              '${progress.level}',
              style: textTheme.titleLarge?.copyWith(
                color: Colors.indigo,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${progress.level}',
                  style: textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value:
                        progress.xpInCurrentLevel / ProgressProvider.xpPerLevel,
                    minHeight: 10,
                    backgroundColor: Colors.white24,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${progress.xpInCurrentLevel} / '
                  '${ProgressProvider.xpPerLevel} XP to next level',
                  style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _StreakBadge(days: progress.currentStreak),
        ],
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.local_fire_department,
          size: 32,
          color: days > 0 ? Colors.orangeAccent : Colors.white38,
        ),
        Text(
          '$days day${days == 1 ? '' : 's'}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
