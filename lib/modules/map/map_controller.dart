import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../app/utils/geo_utils.dart';
import '../../data/models/category_model.dart';
import '../../data/models/place_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../auth/auth_controller.dart';
import '../city/city_controller.dart';

class PlaceMapController extends GetxController {
  final PlaceRepository _placeRepo = PlaceRepository();
  final CategoryRepository _catRepo = CategoryRepository();

  final MapController mapController = MapController();

  final RxList<PlaceModel> places = <PlaceModel>[].obs;
  final RxList<CategoryModel> mainCategories = <CategoryModel>[].obs;
  final RxnInt selectedCategoryId = RxnInt();
  final RxString searchQuery = ''.obs;
  final RxBool onlyNearby = false.obs;
  final Rx<LatLng> center = const LatLng(35.6892, 51.3890).obs;
  final Rx<LatLng?> userLocation = Rx<LatLng?>(null);
  final Rx<PlaceModel?> selectedPlace = Rx<PlaceModel?>(null);
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadMapData();
    ever(Get.find<CityController>().selectedCity, (_) {
      selectedPlace.value = null;
      loadMapData(moveCameraToCity: true);
    });
  }

  Future<void> loadMapData({bool moveCameraToCity = false}) async {
    isLoading.value = true;
    try {
      final city = Get.find<CityController>().selectedCity.value;
      final user = Get.find<AuthController>().currentUser.value;
      if (city != null) {
        center.value = LatLng(city.latitude, city.longitude);
        if (moveCameraToCity) {
          try {
            mapController.move(center.value, 12.5);
          } catch (_) {}
        }
      }
      mainCategories.value = await _catRepo.getMainCategories();
      var loaded = await _placeRepo.getPlaces(
        cityId: city?.id,
        categoryId: selectedCategoryId.value,
        searchQuery: searchQuery.value,
        currentUserId: user?.id,
      );

      if (onlyNearby.value) {
        final ref = userLocation.value ?? center.value;
        loaded = loaded.where((p) {
          final dist = GeoUtils.distanceInMeters(
            ref.latitude,
            ref.longitude,
            p.latitude,
            p.longitude,
          );
          return dist <= 5000; // شعاع ۵ کیلومتر
        }).toList();
      }
      places.value = loaded;
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(int? catId) {
    selectedCategoryId.value = selectedCategoryId.value == catId ? null : catId;
    loadMapData();
  }

  void updateSearch(String q) {
    searchQuery.value = q;
    loadMapData();
  }

  void toggleNearbyFilter() {
    onlyNearby.value = !onlyNearby.value;
    loadMapData();
  }

  Future<void> locateUser() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar('موقعیت مکانی', 'لطفاً GPS دستگاه خود را روشن کنید');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        Get.snackbar('دسترسی موقعیت', 'مجوز دسترسی به موقعیت مکانی داده نشد');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final point = LatLng(pos.latitude, pos.longitude);
      userLocation.value = point;
      mapController.move(point, 14.5);
    } catch (e) {
      Get.snackbar('خطا', 'دریافت موقعیت GPS امکان‌پذیر نشد');
    }
  }
}
