import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_theme.dart';
import 'city_controller.dart';

class CitySelectionView extends StatelessWidget {
  const CitySelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CityController>();
    final bool canGoBack = Get.arguments == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('انتخاب شهر'),
        automaticallyImplyLeading: canGoBack,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (val) => controller.filterCities(query: val),
              decoration: const InputDecoration(
                hintText: 'جستجوی نام شهر یا استان...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          // فیلتر استان‌ها
          SizedBox(
            height: 46,
            child: Obx(
              () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: const Text('همه استان‌ها'),
                      selected: controller.selectedProvinceId.value == null,
                      onSelected: (_) => controller.filterCities(provinceId: null),
                    ),
                  ),
                  ...controller.provinces.map(
                    (prov) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(prov.name),
                        selected: controller.selectedProvinceId.value == prov.id,
                        onSelected: (_) => controller.filterCities(provinceId: prov.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.cities.isEmpty) {
                return const Center(
                  child: Text(
                    'شهری با این مشخصات یافت نشد',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.cities.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, index) {
                  final city = controller.cities[index];
                  final isSelected = controller.selectedCity.value?.id == city.id;
                  return Card(
                    child: ListTile(
                      onTap: () => controller.selectCity(
                        city,
                        navigateToMain: !canGoBack,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: isSelected
                            ? AppTheme.primaryColor
                            : AppTheme.primaryColor.withOpacity(0.12),
                        child: Icon(
                          Icons.location_city_rounded,
                          color: isSelected ? Colors.white : AppTheme.primaryColor,
                        ),
                      ),
                      title: Text(
                        city.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('استان ${city.provinceName}'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${city.placesCount} مکان',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
