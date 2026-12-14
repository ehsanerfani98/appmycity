import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/config/app_config.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/validators.dart';
import '../../data/models/category_model.dart';
import '../../data/models/city_model.dart';
import 'add_place_controller.dart';

class AddPlaceView extends StatelessWidget {
  const AddPlaceView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddPlaceController>();

    return Scaffold(
      appBar: AppBar(title: const Text('ثبت مکان جدید')),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: controller.nameCtrl,
              validator: (v) => Validators.validateRequired(v, 'نام مکان'),
              decoration: const InputDecoration(
                labelText: 'نام مکان *',
                hintText: 'مثلاً: کافه کتاب بهار',
                prefixIcon: Icon(Icons.storefront_rounded),
              ),
            ),
            const SizedBox(height: 12),

            // انتخاب دسته‌بندی اصلی و زیرمجموعه
            Obx(
              () => DropdownButtonFormField<CategoryModel>(
                value: controller.selectedMainCategory.value,
                decoration: const InputDecoration(
                  labelText: 'دسته‌بندی اصلی *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: controller.mainCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: controller.onMainCategoryChanged,
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => DropdownButtonFormField<CategoryModel>(
                value: controller.selectedSubCategory.value,
                decoration: const InputDecoration(
                  labelText: 'زیرمجموعه دسته‌بندی *',
                  prefixIcon: Icon(Icons.subdirectory_arrow_left_rounded),
                ),
                items: controller.subCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => controller.selectedSubCategory.value = v,
              ),
            ),
            const SizedBox(height: 12),

            // شهر و منطقه
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => DropdownButtonFormField<CityModel>(
                      value: controller.selectedCity.value,
                      decoration: const InputDecoration(labelText: 'شهر *'),
                      items: controller.cities
                          .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                          .toList(),
                      onChanged: controller.onCityChanged,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: controller.districtCtrl,
                    decoration: const InputDecoration(
                      labelText: 'منطقه / محله',
                      hintText: 'مثلاً: ونک',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: controller.addressCtrl,
              validator: (v) => Validators.validateRequired(v, 'آدرس متنی'),
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'آدرس متنی *',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // انتخاب موقعیت روی نقشه (دستی یا GPS)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'موقعیت دقیق روی نقشه *',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Obx(
                  () => TextButton.icon(
                    onPressed: controller.isGettingGps.value ? null : controller.useCurrentGps,
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(
                      controller.isGettingGps.value ? 'در حال دریافت...' : 'موقعیت فعلی GPS',
                    ),
                  ),
                ),
              ],
            ),
            const Text(
              'برای انتخاب دقیق، روی نقطه موردنظر در نقشه ضربه بزنید:',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 210,
                child: Obx(
                  () => FlutterMap(
                    options: MapOptions(
                      initialCenter: controller.pickedLocation.value,
                      initialZoom: 13.5,
                      onTap: (_, point) => controller.setPickedLocation(point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.appmycity.appmycity',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: controller.pickedLocation.value,
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.location_pin,
                              color: AppTheme.dangerColor,
                              size: 42,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Obx(
              () => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'مختصات انتخاب‌شده: ${controller.pickedLocation.value.latitude.toStringAsFixed(5)}, ${controller.pickedLocation.value.longitude.toStringAsFixed(5)}',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: controller.descCtrl,
              validator: (v) => Validators.validateRequired(v, 'توضیحات مکان'),
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'توضیحات و معرفی مکان *',
                hintText: 'ویژگی‌ها، تجربه شما و نکات مهم برای سایر کاربران...',
              ),
            ),
            const SizedBox(height: 12),

            // تصاویر مکان
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('تصاویر مکان (اختیاری)', style: TextStyle(fontWeight: FontWeight.w700)),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => controller.pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('گالری'),
                    ),
                    TextButton.icon(
                      onPressed: () => controller.pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('دوربین'),
                    ),
                  ],
                ),
              ],
            ),
            Obx(() {
              if (controller.imagePaths.isEmpty) {
                return const SizedBox.shrink();
              }
              return SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.imagePaths.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(controller.imagePaths[idx]),
                            width: 92,
                            height: 92,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          left: 2,
                          child: InkWell(
                            onTap: () => controller.removeImage(idx),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(4),
                              child: const Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 12),

            // فیلدهای اختیاری
            TextFormField(
              controller: controller.phoneCtrl,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'شماره تماس مکان (اختیاری)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.websiteCtrl,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'وب‌سایت یا شبکه اجتماعی (اختیاری)',
                prefixIcon: Icon(Icons.language_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.hoursCtrl,
              decoration: const InputDecoration(
                labelText: 'ساعات فعالیت (اختیاری)',
                hintText: 'مثلاً: ۹:۰۰ تا ۲۲:۰۰',
                prefixIcon: Icon(Icons.access_time_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.extraInfoCtrl,
              decoration: const InputDecoration(
                labelText: 'اطلاعات تکمیلی متناسب با دسته‌بندی (اختیاری)',
                hintText: 'مثلاً: دارای پارکینگ، فضای باز، وای‌فای رایگان',
                prefixIcon: Icon(Icons.info_outline_rounded),
              ),
            ),

            if (AppConfig.isOffline) ...[
              const SizedBox(height: 8),
              Obx(
                () => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'انتشار فوری در حالت تست آفلاین',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'در نسخه آنلاین مکان پس از تأیید پنل مدیریت منتشر می‌شود',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  value: controller.autoApproveOffline.value,
                  onChanged: (v) => controller.autoApproveOffline.value = v,
                ),
              ),
            ],

            const SizedBox(height: 18),
            Obx(
              () => ElevatedButton.icon(
                onPressed: controller.isSubmitting.value ? null : controller.submitPlace,
                icon: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: Text(controller.isSubmitting.value ? 'در حال ثبت...' : 'ثبت مکان'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
