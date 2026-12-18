import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/level_card.dart';
import '../widgets/library_deck_card.dart';

/// The home tab: player level, daily goal and the user's decks.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key, required this.onBrowseDecks});

  /// Switches to the Discover tab (used by the empty state button).
  final VoidCallback onBrowseDecks;

  @override
  Widget build(BuildContext context) {
    final decks = context.watch<LibraryProvider>().decks;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('FlashQuest', style: textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text('Learn a little every day ✨', style: textTheme.bodyMedium),
        const SizedBox(height: 16),
        const LevelCard(),
        const SizedBox(height: 12),
        const DailyGoalCard(),
        const SizedBox(height: 24),
        Text('My decks', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        if (decks.isEmpty)
          _EmptyLibrary(onBrowseDecks: onBrowseDecks)
        else
          for (final deck in decks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LibraryDeckCard(deck: deck),
            ),
      ],
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onBrowseDecks});

  final VoidCallback onBrowseDecks;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.auto_stories, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Your library is empty.\nDownload your first deck to start!',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onBrowseDecks,
              icon: const Icon(Icons.explore),
              label: const Text('Browse decks'),
            ),
          ],
        ),
      ),
    );
  }
}
