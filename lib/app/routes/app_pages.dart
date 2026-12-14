import 'package:get/get.dart';
import '../../modules/add_place/add_place_controller.dart';
import '../../modules/add_place/add_place_view.dart';
import '../../modules/auth/login_view.dart';
import '../../modules/auth/otp_view.dart';
import '../../modules/auth/splash_view.dart';
import '../../modules/city/city_selection_view.dart';
import '../../modules/favorites/favorites_controller.dart';
import '../../modules/home/home_controller.dart';
import '../../modules/main_shell/main_shell_controller.dart';
import '../../modules/main_shell/main_shell_view.dart';
import '../../modules/map/map_controller.dart';
import '../../modules/place_detail/place_detail_controller.dart';
import '../../modules/place_detail/place_detail_view.dart';
import '../../modules/profile/profile_controller.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
    ),
    GetPage(
      name: AppRoutes.otp,
      page: () => const OtpView(),
    ),
    GetPage(
      name: AppRoutes.citySelection,
      page: () => const CitySelectionView(),
    ),
    GetPage(
      name: AppRoutes.mainShell,
      page: () => const MainShellView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MainShellController());
        Get.lazyPut(() => HomeController());
        Get.lazyPut(() => PlaceMapController());
        Get.lazyPut(() => AddPlaceController());
        Get.lazyPut(() => FavoritesController());
        Get.lazyPut(() => ProfileController());
      }),
    ),
    GetPage(
      name: AppRoutes.placeDetail,
      page: () => const PlaceDetailView(),
      binding: BindingsBuilder(() {
        Get.put(PlaceDetailController());
      }),
    ),
    GetPage(
      name: AppRoutes.addPlace,
      page: () => const AddPlaceView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AddPlaceController());
      }),
    ),
  ];
}
