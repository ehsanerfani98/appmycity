import 'dart:io';
import 'package:flutter/material.dart';
import '../app/theme/app_theme.dart';
import '../app/utils/category_icons.dart';
import '../data/models/place_model.dart';

class PlaceCard extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final String? distanceLabel;
  final bool compact;

  const PlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.onFavoriteTap,
    this.distanceLabel,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = CategoryVisuals.parseColor(place.categoryColor);
    final catIcon = CategoryVisuals.getIcon(place.categoryIcon);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: compact ? 245 : double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // هدر تصویری یا بنر دسته‌بندی
              Stack(
                children: [
                  SizedBox(
                    height: compact ? 118 : 150,
                    width: double.infinity,
                    child: _buildCover(catColor, catIcon),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(catIcon, size: 13, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            place.categoryName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (onFavoriteTap != null)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Material(
                        color: Colors.white.withOpacity(0.9),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onFavoriteTap,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              place.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                              color: place.isFavorite
                                  ? AppTheme.dangerColor
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (place.status == 'pending')
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade700,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'در انتظار تأیید',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.star_rounded, size: 16, color: AppTheme.secondaryColor),
                        const SizedBox(width: 2),
                        Text(
                          place.avgRating > 0 ? place.avgRating.toStringAsFixed(1) : 'جدید',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            place.district.isNotEmpty
                                ? '${place.cityName}، ${place.district}'
                                : place.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ),
                        if (distanceLabel != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            distanceLabel!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 6),
                      Text(
                        place.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCover(Color catColor, IconData catIcon) {
    if (place.images.isNotEmpty) {
      final first = place.images.first;
      if (first.startsWith('http://') || first.startsWith('https://')) {
        return Image.network(
          first,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderCover(catColor, catIcon),
        );
      }
      final file = File(first);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    return _placeholderCover(catColor, catIcon);
  }

  Widget _placeholderCover(Color catColor, IconData catIcon) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [catColor.withOpacity(0.85), catColor.withOpacity(0.55)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Center(
        child: Icon(catIcon, size: 46, color: Colors.white.withOpacity(0.85)),
      ),
    );
  }
}
