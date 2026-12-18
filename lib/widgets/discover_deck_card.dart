import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/deck_info.dart';
import 'deck_icon.dart';

/// One deck from the API on the Discover screen.
class DiscoverDeckCard extends StatelessWidget {
  const DiscoverDeckCard({
    super.key,
    required this.deckInfo,
    required this.isInLibrary,
  });

  final DeckInfo deckInfo;
  final bool isInLibrary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/deck/${deckInfo.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              DeckIcon(deckId: deckInfo.id),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deckInfo.title,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${deckInfo.cardCount} cards available',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                isInLibrary ? Icons.check_circle : Icons.add_circle_outline,
                color: isInLibrary
                    ? Colors.green
                    : Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
