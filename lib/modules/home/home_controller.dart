import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../../app/utils/geo_utils.dart';
import '../../data/models/category_model.dart';
import '../../data/models/place_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../auth/auth_controller.dart';
import '../city/city_controller.dart';

class HomeController extends GetxController {
  final PlaceRepository _placeRepo = PlaceRepository();
  final CategoryRepository _catRepo = CategoryRepository();

  final RxList<CategoryModel> mainCategories = <CategoryModel>[].obs;
  final RxList<PlaceModel> allCityPlaces = <PlaceModel>[].obs;
  final RxnInt selectedCategoryId = RxnInt();
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final Rx<Position?> userPosition = Rx<Position?>(null);

  @override
  void onInit() {
    super.onInit();
    loadData();
    _tryGetLocation();
    ever(Get.find<CityController>().selectedCity, (_) => loadData());
  }

  Future<void> _tryGetLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
        userPosition.value = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
        );
      }
    } catch (_) {
      // در حالت آفلاین یا نبود GPS بدون خطا ادامه می‌دهد
    }
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final city = Get.find<CityController>().selectedCity.value;
      final user = Get.find<AuthController>().currentUser.value;
      mainCategories.value = await _catRepo.getMainCategories();
      allCityPlaces.value = await _placeRepo.getPlaces(
        cityId: city?.id,
        categoryId: selectedCategoryId.value,
        searchQuery: searchQuery.value,
        currentUserId: user?.id,
        includePendingForUser: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(int? catId) {
    selectedCategoryId.value = selectedCategoryId.value == catId ? null : catId;
    loadData();
  }

  void updateSearch(String q) {
    searchQuery.value = q;
    loadData();
  }

  Future<void> toggleFavorite(PlaceModel place) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    final newState = await _placeRepo.toggleFavorite(user.id, place.id);
    final idx = allCityPlaces.indexWhere((p) => p.id == place.id);
    if (idx != -1) {
      allCityPlaces[idx] = allCityPlaces[idx].copyWith(isFavorite: newState);
    }
  }

  String? distanceTextFor(PlaceModel place) {
    final pos = userPosition.value;
    if (pos == null) return null;
    final meters = GeoUtils.distanceInMeters(
      pos.latitude,
      pos.longitude,
      place.latitude,
      place.longitude,
    );
    return GeoUtils.formatDistance(meters);
  }

  List<PlaceModel> get featuredPlaces =>
      allCityPlaces.where((p) => p.isFeatured).toList();

  List<PlaceModel> get popularPlaces {
    final list = [...allCityPlaces];
    list.sort((a, b) => b.viewsCount.compareTo(a.viewsCount));
    return list.take(8).toList();
  }

  List<PlaceModel> get topRatedPlaces {
    final list = [...allCityPlaces];
    list.sort((a, b) => b.avgRating.compareTo(a.avgRating));
    return list.take(8).toList();
  }

  List<PlaceModel> get hiddenGems =>
      allCityPlaces.where((p) => p.isHiddenGem).toList();

  List<PlaceModel> get nearbyPlaces {
    final pos = userPosition.value;
    final city = Get.find<CityController>().selectedCity.value;
    final refLat = pos?.latitude ?? city?.latitude ?? 35.6892;
    final refLng = pos?.longitude ?? city?.longitude ?? 51.3890;

    final list = [...allCityPlaces];
    list.sort((a, b) {
      final da = GeoUtils.distanceInMeters(refLat, refLng, a.latitude, a.longitude);
      final db = GeoUtils.distanceInMeters(refLat, refLng, b.latitude, b.longitude);
      return da.compareTo(db);
    });
    return list.take(8).toList();
  }

  List<PlaceModel> get recentPlaces => allCityPlaces.take(10).toList();
}
