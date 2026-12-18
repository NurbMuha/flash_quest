import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/progress_provider.dart';

/// Progress towards today's goal of reviewed cards.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final reviewsToday = context.watch<ProgressProvider>().reviewsToday;
    const goal = ProgressProvider.dailyGoal;
    const bonus = ProgressProvider.dailyGoalBonusXp;
    final isComplete = reviewsToday >= goal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              // A Stack puts the number on top of the round progress ring.
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: (reviewsToday / goal).clamp(0.0, 1.0),
                    strokeWidth: 6,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    color: isComplete ? Colors.green : null,
                  ),
                  Center(
                    child: isComplete
                        ? const Icon(Icons.check, color: Colors.green)
                        : Text('$reviewsToday'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily goal',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    isComplete
                        ? 'Goal complete! +$bonus XP bonus earned'
                        : 'Review $goal cards today for +$bonus bonus XP',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
