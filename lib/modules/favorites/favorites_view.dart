import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../widgets/place_card.dart';
import 'favorites_controller.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FavoritesController>();

    return Scaffold(
      appBar: AppBar(title: const Text('مکان‌های موردعلاقه')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.favorites.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border_rounded, size: 56, color: AppTheme.textSecondary),
                  SizedBox(height: 12),
                  Text(
                    'هنوز مکانی به علاقه‌مندی‌ها اضافه نشده است',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'با لمس آیکون قلب روی هر مکان، آن را برای دسترسی سریع ذخیره کنید.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadFavorites,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, idx) {
              final place = controller.favorites[idx];
              return PlaceCard(
                place: place,
                onTap: () => Get.toNamed(AppRoutes.placeDetail, arguments: place.id),
                onFavoriteTap: () => controller.removeFavorite(place),
              );
            },
          ),
        );
      }),
    );
  }
}
