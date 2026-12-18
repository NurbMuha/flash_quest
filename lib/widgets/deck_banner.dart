import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../utils/category_style.dart';
import 'deck_icon.dart';

/// The big colored header of the Deck Detail screen.
///
/// Built with a [Stack]: the gradient is the bottom layer, and the
/// back button, favorite button, icon and title are placed on top of it
/// with [Positioned].
class DeckBanner extends StatelessWidget {
  const DeckBanner({
    super.key,
    required this.deckId,
    required this.subtitle,
    this.trailing,
  });

  final String deckId;
  final String subtitle;

  /// Optional widget in the top-right corner (the favorite button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(deckId);
    final topPadding = MediaQuery.paddingOf(context).top; // notch height

    return SizedBox(
      height: 240 + topPadding,
      child: Stack(
        children: [
          // Layer 1: gradient background that fills the whole Stack.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [style.color, style.color.withValues(alpha: 0.6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          // Layer 2: a big faded icon as decoration.
          Positioned(
            right: -30,
            bottom: -30,
            child: Icon(
              style.icon,
              size: 200,
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          // Layer 3: back button (top-left).
          Positioned(
            top: topPadding + 8,
            left: 8,
            child: IconButton.filledTonal(
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/'),
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          // Layer 4: favorite button (top-right).
          if (trailing != null)
            Positioned(top: topPadding + 8, right: 8, child: trailing!),
          // Layer 5: icon + title (bottom-left).
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Row(
              children: [
                DeckIcon(deckId: deckId, size: 72),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        style.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
