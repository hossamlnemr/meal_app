import 'package:flutter/material.dart';

class RatingBar extends StatelessWidget {
  const RatingBar({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.size = 32,
  });

  final double rating;
  final Function(double) onRatingChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1.0;
        return GestureDetector(
          onTap: () => onRatingChanged(starValue),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Icon(
              starValue <= rating ? Icons.star_rounded : Icons.star_border_rounded,
              key: ValueKey('$index-${starValue <= rating}'),
              color: Colors.amber,
              size: size,
            ),
          ),
        );
      }),
    );
  }
}
