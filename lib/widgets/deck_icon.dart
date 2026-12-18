import 'package:flutter/material.dart';

import '../utils/category_style.dart';

/// The colored square with the deck's icon.
///
/// It is wrapped in a [Hero], so when you open a deck the icon "flies"
/// from the list into the big banner on the Deck Detail screen.
class DeckIcon extends StatelessWidget {
  const DeckIcon({super.key, required this.deckId, this.size = 52});

  final String deckId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(deckId);

    return Hero(
      tag: 'deck-icon-$deckId',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: style.color,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Icon(style.icon, color: Colors.white, size: size * 0.55),
      ),
    );
  }
}
