import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/deck.dart';
import '../utils/category_style.dart';
import 'deck_icon.dart';

/// One downloaded deck in the Library list.
class LibraryDeckCard extends StatelessWidget {
  const LibraryDeckCard({super.key, required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(deck.id);
    final dueCount = deck.dueCount(DateTime.now());
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/deck/${deck.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              DeckIcon(deckId: deck.id),
              const SizedBox(width: 12),
              // Expanded lets the text take the remaining width
              // and prevents RenderFlex overflow on small screens.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            style.title,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (deck.isFavorite) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.favorite,
                            size: 16,
                            color: Colors.red,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${deck.cards.length} cards · ${deck.newCount} new',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _DueChip(dueCount: dueCount),
            ],
          ),
        ),
      ),
    );
  }
}

class _DueChip extends StatelessWidget {
  const _DueChip({required this.dueCount});

  final int dueCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDone = dueCount == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? colors.secondaryContainer : colors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isDone ? 'Done ✓' : '$dueCount due',
        style: TextStyle(
          color: isDone ? colors.onSecondaryContainer : colors.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
