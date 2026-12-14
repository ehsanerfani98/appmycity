import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/config/app_config.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../app/utils/validators.dart';
import '../../widgets/rating_stars.dart';
import '../auth/auth_controller.dart';
import '../city/city_controller.dart';
import '../home/home_controller.dart';
import 'profile_controller.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authCtrl = Get.find<AuthController>();
    final cityCtrl = Get.find<CityController>();
    final profileCtrl = Get.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب کاربری'),
        actions: [
          IconButton(
            tooltip: 'خروج از حساب',
            icon: const Icon(Icons.logout_rounded, color: AppTheme.dangerColor),
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('خروج از حساب کاربری'),
                  content: const Text('آیا مطمئن هستید که می‌خواهید از حساب خود خارج شوید؟'),
                  actions: [
                    TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerColor),
                      onPressed: () {
                        Get.back();
                        authCtrl.logout();
                      },
                      child: const Text('خروج'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: profileCtrl.loadUserActivity,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // کارت اطلاعات کاربر
            Obx(() {
              final user = authCtrl.currentUser.value;
              final city = cityCtrl.selectedCity.value;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.15),
                        child: Text(
                          (user?.displayName.isNotEmpty ?? false)
                              ? user!.displayName[0]
                              : 'ک',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.displayName ?? 'کاربر شهر من',
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user != null ? Validators.maskPhone(user.phone) : '',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'شهر فعال: ${city?.name ?? 'انتخاب نشده'}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'ویرایش نام نمایشی',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showEditProfileDialog(authCtrl),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 12),

            // آمار فعالیت کاربر
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'مکان‌های ثبت‌شده',
                      value: '${profileCtrl.myPlaces.length}',
                      icon: Icons.place_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'نظرات ثبت‌شده',
                      value: '${profileCtrl.myReviews.length}',
                      icon: Icons.reviews_outlined,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // تنظیمات تغییر شهر و سوییچ SQLite / API
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_city_rounded, color: AppTheme.primaryColor),
                    title: const Text('تغییر شهر اصلی'),
                    subtitle: Obx(() => Text(cityCtrl.selectedCity.value?.name ?? 'انتخاب شهر')),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () => Get.toNamed(AppRoutes.citySelection, arguments: true),
                  ),
                  const Divider(height: 1),
                  Obx(
                    () => ListTile(
                      leading: const Icon(Icons.storage_rounded, color: AppTheme.primaryColor),
                      title: const Text('حالت اتصال داده (SQLite / API)'),
                      subtitle: Text(
                        profileCtrl.dataSourceMode.value == DataSourceMode.offlineSqlite
                            ? 'فعال: دیتابیس آفلاین SQLite (تست آفلاین)'
                            : 'فعال: سرور API (${profileCtrl.apiBaseUrl.value})',
                      ),
                      trailing: const Icon(Icons.tune_rounded),
                      onTap: () => _showDataSourceDialog(profileCtrl),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // مکان‌های ثبت‌شده توسط کاربر
            const Text(
              'مکان‌های ثبت‌شده من',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (profileCtrl.myPlaces.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'هنوز مکانی ثبت نکرده‌اید.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                );
              }
              return Column(
                children: profileCtrl.myPlaces
                    .map(
                      (p) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () => Get.toNamed(AppRoutes.placeDetail, arguments: p.id),
                          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('${p.cityName} • ${p.categoryName}'),
                          trailing: Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              p.status == 'approved' ? 'منتشرشده' : 'در انتظار تأیید',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            }),

            const SizedBox(height: 20),

            // نظرات ثبت‌شده توسط کاربر
            const Text(
              'نظرات و امتیازهای من',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (profileCtrl.myReviews.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'هنوز نظری ثبت نکرده‌اید.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                );
              }
              return Column(
                children: profileCtrl.myReviews
                    .map(
                      (r) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () => Get.toNamed(AppRoutes.placeDetail, arguments: r.placeId),
                          title: Text(r.placeName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              RatingStars(rating: r.rating.toDouble(), size: 15),
                              const SizedBox(height: 4),
                              Text(r.comment, maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(AuthController authCtrl) {
    final nameCtrl = TextEditingController(text: authCtrl.currentUser.value?.displayName ?? '');
    Get.dialog(
      AlertDialog(
        title: const Text('ویرایش نام نمایشی'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'نام نمایشی'),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Get.back();
              authCtrl.updateProfile(displayName: nameCtrl.text.trim());
            },
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
  }

  void _showDataSourceDialog(ProfileController profileCtrl) {
    final mode = profileCtrl.dataSourceMode.value.obs;
    final urlCtrl = TextEditingController(text: profileCtrl.apiBaseUrl.value);

    Get.dialog(
      AlertDialog(
        title: const Text('تنظیم منبع داده'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => RadioListTile<DataSourceMode>(
                  title: const Text('آفلاین (SQLite)'),
                  subtitle: const Text('مناسب تست آفلاین بدون نیاز به سرور'),
                  value: DataSourceMode.offlineSqlite,
                  groupValue: mode.value,
                  onChanged: (v) {
                    if (v != null) mode.value = v;
                  },
                ),
              ),
              Obx(
                () => RadioListTile<DataSourceMode>(
                  title: const Text('آنلاین (REST API)'),
                  subtitle: const Text('اتصال مستقیم به سرور مرکزی'),
                  value: DataSourceMode.remoteApi,
                  groupValue: mode.value,
                  onChanged: (v) {
                    if (v != null) mode.value = v;
                  },
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: urlCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'آدرس Base URL سرور API',
                  hintText: 'https://api.appmycity.ir/api/v1',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              profileCtrl.switchDataSource(mode.value, customApiUrl: urlCtrl.text);
              if (Get.isRegistered<HomeController>()) {
                Get.find<HomeController>().loadData();
              }
            },
            child: const Text('اعمال تغییرات'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryColor),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
