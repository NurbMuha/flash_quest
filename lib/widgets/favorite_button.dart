import 'package:flutter/material.dart';

/// A heart button that "pops" (grows and shrinks) when tapped.
///
/// It is a StatefulWidget because it keeps its own small piece of state:
/// [_isPressed], used only for the pop animation. The real favorite value
/// lives in LibraryProvider and is passed in as [isFavorite].
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _isPressed = false;

  Future<void> _handleTap() async {
    widget.onPressed();

    setState(() => _isPressed = true); // grow
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!mounted) return; // the screen may have been closed meanwhile
    setState(() => _isPressed = false); // shrink back
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 1.3 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: IconButton.filledTonal(
        onPressed: _handleTap,
        tooltip: widget.isFavorite
            ? 'Remove from favorites'
            : 'Add to favorites',
        icon: Icon(
          widget.isFavorite ? Icons.favorite : Icons.favorite_border,
          color: widget.isFavorite ? Colors.red : null,
        ),
      ),
    );
  }
}
