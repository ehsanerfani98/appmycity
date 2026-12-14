import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/config/app_config.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/category_icons.dart';
import '../../data/models/place_model.dart';
import '../../widgets/place_card.dart';
import '../city/city_controller.dart';
import 'home_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final cityCtrl = Get.find<CityController>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final city = cityCtrl.selectedCity.value;
          return InkWell(
            onTap: () => Get.toNamed(AppRoutes.citySelection, arguments: true),
            borderRadius: BorderRadius.circular(10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_rounded, color: AppTheme.primaryColor, size: 22),
                const SizedBox(width: 4),
                Text(city?.name ?? 'انتخاب شهر'),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          );
        }),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Chip(
              visualDensity: VisualDensity.compact,
              backgroundColor: AppConfig.isOffline
                  ? Colors.amber.shade50
                  : Colors.teal.shade50,
              label: Text(
                AppConfig.isOffline ? 'آفلاین SQLite' : 'آنلاین API',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppConfig.isOffline
                      ? Colors.amber.shade900
                      : AppTheme.primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadData,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // نوار جستجو
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: TextField(
                onChanged: controller.updateSearch,
                decoration: const InputDecoration(
                  hintText: 'جستجوی رستوران، کافه، پارک، خدمات...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),

            // دسته‌بندی‌های پرطرفدار
            SizedBox(
              height: 46,
              child: Obx(
                () => ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: const Text('همه'),
                        selected: controller.selectedCategoryId.value == null,
                        onSelected: (_) => controller.selectCategory(null),
                      ),
                    ),
                    ...controller.mainCategories.map((cat) {
                      final selected = controller.selectedCategoryId.value == cat.id;
                      final color = CategoryVisuals.parseColor(cat.colorHex);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          avatar: Icon(
                            CategoryVisuals.getIcon(cat.iconName),
                            size: 17,
                            color: selected ? AppTheme.primaryColor : color,
                          ),
                          label: Text(cat.name),
                          selected: selected,
                          onSelected: (_) => controller.selectCategory(cat.id),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            Obx(() {
              if (controller.isLoading.value) {
                return const Padding(
                  padding: EdgeInsets.only(top: 64),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (controller.allCityPlaces.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 54, color: AppTheme.textSecondary),
                      const SizedBox(height: 12),
                      const Text(
                        'مکانی در این شهر یا با این فیلتر یافت نشد',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'می‌توانید اولین نفری باشید که مکان جدیدی در این شهر ثبت می‌کند!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                );
              }

              // اگر جستجو یا فیلتر فعال باشد، لیست نتایج مستقیم نمایش داده می‌شود
              if (controller.searchQuery.value.isNotEmpty ||
                  controller.selectedCategoryId.value != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نتایج (${controller.allCityPlaces.length} مکان)',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      ...controller.allCityPlaces.map(
                        (place) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: PlaceCard(
                            place: place,
                            distanceLabel: controller.distanceTextFor(place),
                            onTap: () => _openDetail(place),
                            onFavoriteTap: () => controller.toggleFavorite(place),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              // بخش‌های صفحه اصلی مطابق بخش ۴.۹ پروپوزال
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (controller.featuredPlaces.isNotEmpty)
                    _buildHorizontalSection(
                      title: 'مکان‌های پیشنهادی و منتخب',
                      icon: Icons.auto_awesome_rounded,
                      places: controller.featuredPlaces,
                      controller: controller,
                    ),
                  _buildHorizontalSection(
                    title: 'مکان‌های محبوب شهر',
                    icon: Icons.local_fire_department_rounded,
                    places: controller.popularPlaces,
                    controller: controller,
                  ),
                  _buildHorizontalSection(
                    title: 'دارای بالاترین امتیاز',
                    icon: Icons.star_rounded,
                    places: controller.topRatedPlaces,
                    controller: controller,
                  ),
                  _buildHorizontalSection(
                    title: 'نزدیک به موقعیت شما',
                    icon: Icons.near_me_rounded,
                    places: controller.nearbyPlaces,
                    controller: controller,
                  ),
                  if (controller.hiddenGems.isNotEmpty)
                    _buildHorizontalSection(
                      title: 'مکان‌های کمترشناخته‌شده',
                      icon: Icons.diamond_outlined,
                      places: controller.hiddenGems,
                      controller: controller,
                    ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                    child: Row(
                      children: [
                        Icon(Icons.new_releases_outlined, size: 20, color: AppTheme.primaryColor),
                        SizedBox(width: 6),
                        Text(
                          'مکان‌های تازه ثبت‌شده',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  ...controller.recentPlaces.map(
                    (place) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: PlaceCard(
                        place: place,
                        distanceLabel: controller.distanceTextFor(place),
                        onTap: () => _openDetail(place),
                        onFavoriteTap: () => controller.toggleFavorite(place),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalSection({
    required String title,
    required IconData icon,
    required List<PlaceModel> places,
    required HomeController controller,
  }) {
    if (places.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppTheme.primaryColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 208,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: places.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, index) {
              final place = places[index];
              return PlaceCard(
                place: place,
                compact: true,
                distanceLabel: controller.distanceTextFor(place),
                onTap: () => _openDetail(place),
                onFavoriteTap: () => controller.toggleFavorite(place),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openDetail(PlaceModel place) {
    Get.toNamed(AppRoutes.placeDetail, arguments: place.id);
  }
}
