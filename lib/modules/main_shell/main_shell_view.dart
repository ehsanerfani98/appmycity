import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../add_place/add_place_view.dart';
import '../favorites/favorites_controller.dart';
import '../favorites/favorites_view.dart';
import '../home/home_view.dart';
import '../map/map_view.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_view.dart';
import 'main_shell_controller.dart';

class MainShellView extends StatelessWidget {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainShellController>();

    final pages = const [
      HomeView(),
      MapView(),
      AddPlaceView(),
      FavoritesView(),
      ProfileView(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: (index) {
            controller.changeTab(index);
            if (index == 3 && Get.isRegistered<FavoritesController>()) {
              Get.find<FavoritesController>().loadFavorites();
            }
            if (index == 4 && Get.isRegistered<ProfileController>()) {
              Get.find<ProfileController>().loadUserActivity();
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore_rounded),
              label: 'خانه',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map_rounded),
              label: 'نقشه',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_location_alt_outlined),
              activeIcon: Icon(Icons.add_location_alt_rounded),
              label: 'ثبت مکان',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline_rounded),
              activeIcon: Icon(Icons.favorite_rounded),
              label: 'علاقه‌مندی',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'پروفایل',
            ),
          ],
        ),
      ),
    );
  }
}
