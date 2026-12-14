import 'package:flutter/material.dart';
import '../app/theme/app_theme.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final ValueChanged<int>? onRatingSelected;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 18,
    this.onRatingSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        IconData icon;
        if (rating >= starValue) {
          icon = Icons.star_rounded;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        final star = Icon(
          icon,
          size: size,
          color: AppTheme.secondaryColor,
        );
        if (onRatingSelected != null) {
          return InkWell(
            onTap: () => onRatingSelected!(starValue),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: star,
            ),
          );
        }
        return star;
      }),
    );
  }
}
