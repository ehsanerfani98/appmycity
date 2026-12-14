import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/category_icons.dart';
import '../../data/models/place_model.dart';
import '../city/city_controller.dart';
import 'map_controller.dart';

class MapView extends StatelessWidget {
  const MapView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlaceMapController>();
    final cityCtrl = Get.find<CityController>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('نقشه ${cityCtrl.selectedCity.value?.name ?? 'شهر'}')),
        actions: [
          IconButton(
            tooltip: 'تغییر شهر',
            icon: const Icon(Icons.location_city_rounded),
            onPressed: () => Get.toNamed(AppRoutes.citySelection, arguments: true),
          ),
        ],
      ),
      body: Stack(
        children: [
          Obx(
            () => FlutterMap(
              mapController: controller.mapController,
              options: MapOptions(
                initialCenter: controller.center.value,
                initialZoom: 12.5,
                onTap: (_, __) => controller.selectedPlace.value = null,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.appmycity.appmycity',
                ),
                MarkerLayer(
                  markers: [
                    if (controller.userLocation.value != null)
                      Marker(
                        point: controller.userLocation.value!,
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.25),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.blue, width: 2.5),
                          ),
                          child: const Icon(Icons.my_location, size: 18, color: Colors.blue),
                        ),
                      ),
                    ...controller.places.map((place) {
                      final color = CategoryVisuals.parseColor(place.categoryColor);
                      final isSelected = controller.selectedPlace.value?.id == place.id;
                      return Marker(
                        point: LatLng(place.latitude, place.longitude),
                        width: isSelected ? 48 : 38,
                        height: isSelected ? 48 : 38,
                        child: GestureDetector(
                          onTap: () => controller.selectedPlace.value = place,
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: isSelected ? 3 : 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Icon(
                              CategoryVisuals.getIcon(place.categoryIcon),
                              color: Colors.white,
                              size: isSelected ? 24 : 18,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),

          // نوار جستجو و فیلتر روی نقشه
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(14),
                  child: TextField(
                    onChanged: controller.updateSearch,
                    decoration: const InputDecoration(
                      hintText: 'جستجوی مکان روی نقشه...',
                      prefixIcon: Icon(Icons.search_rounded),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: Obx(
                    () => ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: FilterChip(
                            label: const Text('اطراف من (۵ کیلومتر)'),
                            selected: controller.onlyNearby.value,
                            onSelected: (_) => controller.toggleNearbyFilter(),
                          ),
                        ),
                        ...controller.mainCategories.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: FilterChip(
                              label: Text(cat.name),
                              selected: controller.selectedCategoryId.value == cat.id,
                              onSelected: (_) => controller.selectCategory(cat.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // دکمه موقعیت فعلی GPS
          Positioned(
            left: 16,
            bottom: 24,
            child: FloatingActionButton.small(
              heroTag: 'gps_btn',
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryColor,
              onPressed: controller.locateUser,
              child: const Icon(Icons.my_location_rounded),
            ),
          ),

          // کارت پیش‌نمایش مکان انتخاب‌شده
          Obx(() {
            final place = controller.selectedPlace.value;
            if (place == null) return const SizedBox.shrink();
            return Positioned(
              right: 16,
              left: 16,
              bottom: 16,
              child: _MapPlacePreviewCard(place: place),
            );
          }),
        ],
      ),
    );
  }
}

class _MapPlacePreviewCard extends StatelessWidget {
  final PlaceModel place;

  const _MapPlacePreviewCard({required this.place});

  Future<void> _navigate() async {
    final geoUri = Uri.parse(
      'geo:${place.latitude},${place.longitude}?q=${place.latitude},${place.longitude}(${Uri.encodeComponent(place.name)})',
    );
    final webUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${place.latitude},${place.longitude}',
    );
    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    place.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.star_rounded, size: 18, color: AppTheme.secondaryColor),
                const SizedBox(width: 2),
                Text(
                  place.avgRating > 0 ? place.avgRating.toStringAsFixed(1) : 'جدید',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${place.categoryName} • ${place.address}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.toNamed(AppRoutes.placeDetail, arguments: place.id),
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                    child: const Text('مشاهده جزئیات'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _navigate,
                  style: OutlinedButton.styleFrom(minimumSize: const Size(110, 42)),
                  icon: const Icon(Icons.directions_rounded, size: 18),
                  label: const Text('مسیریابی'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
