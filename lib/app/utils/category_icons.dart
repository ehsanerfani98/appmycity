import 'package:flutter/material.dart';

class CategoryVisuals {
  static IconData getIcon(String? iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'fastfood':
        return Icons.fastfood_rounded;
      case 'cafe':
        return Icons.local_cafe_rounded;
      case 'icecream':
        return Icons.icecream_rounded;
      case 'bakery':
        return Icons.bakery_dining_rounded;
      case 'park':
        return Icons.park_rounded;
      case 'landscape':
        return Icons.landscape_rounded;
      case 'museum':
        return Icons.account_balance_rounded;
      case 'attractions':
        return Icons.attractions_rounded;
      case 'car_repair':
        return Icons.car_repair_rounded;
      case 'local_car_wash':
        return Icons.local_car_wash_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'storefront':
        return Icons.storefront_rounded;
      case 'local_hospital':
        return Icons.local_hospital_rounded;
      case 'local_pharmacy':
        return Icons.local_pharmacy_rounded;
      case 'content_cut':
        return Icons.content_cut_rounded;
      case 'fitness_center':
        return Icons.fitness_center_rounded;
      case 'build':
        return Icons.build_rounded;
      default:
        return Icons.place_rounded;
    }
  }

  static Color parseColor(String? hex, {Color fallback = const Color(0xFF0D9488)}) {
    if (hex == null || hex.isEmpty) return fallback;
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    if (clean.length == 8) {
      return Color(int.parse(clean, radix: 16));
    }
    return fallback;
  }
}
