import 'dart:math';

import 'package:flutter/material.dart';

/// A card that turns over in 3D: the question on the front,
/// the answer on the back.
///
/// The parent decides which side is visible with [showBack].
/// TweenAnimationBuilder animates the rotation from 0° to 180°.
class FlipCard extends StatelessWidget {
  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    required this.showBack,
    required this.onTap,
  });

  final Widget front;
  final Widget back;
  final bool showBack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: showBack ? pi : 0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        builder: (context, angle, _) {
          // After 90° we are looking at the back side.
          final isBackVisible = angle > pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // adds 3D perspective
              ..rotateY(angle),
            child: isBackVisible
                // Rotate the back side once more, otherwise its text
                // would be shown mirrored.
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _CardFace(isBack: true, child: back),
                  )
                : _CardFace(isBack: false, child: front),
          );
        },
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.isBack, required this.child});

  final bool isBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isBack ? colors.primaryContainer : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      // Long questions scroll inside the card instead of overflowing.
      child: Center(child: SingleChildScrollView(child: child)),
    );
  }
}
