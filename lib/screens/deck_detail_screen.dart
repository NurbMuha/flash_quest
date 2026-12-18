import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/deck.dart';
import '../providers/library_provider.dart';
import '../widgets/deck_banner.dart';
import '../widgets/favorite_button.dart';
import '../widgets/stat_tile.dart';
import '../widgets/tag_chip.dart';

/// Details of one deck: banner, tags, stats and actions.
/// Opened from Library, Discover, or a deep link like
/// flashquest://app/deck/science
class DeckDetailScreen extends StatelessWidget {
  const DeckDetailScreen({super.key, required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final deck = library.deckById(deckId);
    final isDownloading = library.isDownloading(deckId);
    final downloadError = library.downloadErrorFor(deckId);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeckBanner(
              deckId: deckId,
              subtitle: deck == null
                  ? 'Not in your library yet'
                  : '${deck.cards.length} cards in your library',
              trailing: deck == null
                  ? null
                  : FavoriteButton(
                      isFavorite: deck.isFavorite,
                      // context.read inside a callback: we only call a method.
                      onPressed: () => context
                          .read<LibraryProvider>()
                          .toggleFavorite(deckId),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (deck != null) ...[
                    _DeckTags(deck: deck),
                    const SizedBox(height: 16),
                    _DeckStats(deck: deck),
                    const SizedBox(height: 16),
                  ] else ...[
                    const Text(
                      'Download 10 flashcards from this category. '
                      'They are saved on your phone, so you can study offline.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (downloadError != null) ...[
                    _DownloadError(message: downloadError),
                    const SizedBox(height: 16),
                  ],
                  _DeckActions(
                    deckId: deckId,
                    deck: deck,
                    isDownloading: isDownloading,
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

/// Difficulty and topic tags of the cards, shown in a [Wrap]
/// (Wrap moves chips to the next line instead of overflowing).
class _DeckTags extends StatelessWidget {
  const _DeckTags({required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context) {
    final difficulties = deck.cards.map((card) => card.difficulty).toSet();

    // "science:blood-and-cells" -> "blood and cells"
    final topics = deck.cards
        .expand((card) => card.tags)
        .map((tag) => tag.split(':').last.replaceAll('-', ' '))
        .toSet()
        .take(6);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final difficulty in difficulties)
          TagChip(label: difficulty, color: _difficultyColor(difficulty)),
        for (final topic in topics) TagChip(label: '#$topic'),
      ],
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return Colors.green;
      case 'hard':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}

/// Responsive stats: 3 tiles in one row on normal phones,
/// stacked in a column on very narrow screens.
class _DeckStats extends StatelessWidget {
  const _DeckStats({required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tiles = [
      StatTile(
        icon: Icons.schedule,
        value: '${deck.dueCount(now)}',
        label: 'Due now',
        color: Colors.orange,
      ),
      StatTile(
        icon: Icons.fiber_new,
        value: '${deck.newCount}',
        label: 'New',
        color: Colors.blue,
      ),
      StatTile(
        icon: Icons.check_circle,
        value: '${deck.learnedCount(now)}',
        label: 'Learned',
        color: Colors.green,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 300) {
          return Column(children: tiles);
        }
        return Row(children: [for (final tile in tiles) Expanded(child: tile)]);
      },
    );
  }
}

class _DownloadError extends StatelessWidget {
  const _DownloadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Download / Study / Delete buttons.
class _DeckActions extends StatelessWidget {
  const _DeckActions({
    required this.deckId,
    required this.deck,
    required this.isDownloading,
  });

  final String deckId;
  final Deck? deck;
  final bool isDownloading;

  @override
  Widget build(BuildContext context) {
    final downloadButton = OutlinedButton.icon(
      onPressed: isDownloading
          ? null
          : () => context.read<LibraryProvider>().downloadCards(deckId),
      icon: isDownloading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.download),
      label: Text(
        isDownloading
            ? 'Downloading...'
            : deck == null
            ? 'Download 10 cards'
            : 'Add 10 more cards',
      ),
    );

    // Not downloaded yet: only the download button.
    if (deck == null) return downloadButton;

    final dueCount = deck!.dueCount(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: dueCount == 0
              ? null
              : () => context.push('/study/$deckId'),
          icon: const Icon(Icons.play_arrow),
          label: Text(
            dueCount == 0 ? 'All caught up! 🎉' : 'Study $dueCount cards',
          ),
        ),
        const SizedBox(height: 8),
        downloadButton,
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _confirmDelete(context),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Remove deck'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove deck?'),
        content: const Text('All cards and their progress will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<LibraryProvider>().deleteDeck(deckId);
    }
  }
}
