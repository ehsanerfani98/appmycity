import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/city_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/city_repository.dart';
import '../auth/auth_controller.dart';

class CityController extends GetxController {
  final CityRepository _cityRepo = CityRepository();
  final AuthRepository _authRepo = AuthRepository();

  final RxList<ProvinceModel> provinces = <ProvinceModel>[].obs;
  final RxList<CityModel> cities = <CityModel>[].obs;
  final Rx<CityModel?> selectedCity = Rx<CityModel?>(null);
  final RxnInt selectedProvinceId = RxnInt();
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      provinces.value = await _cityRepo.getProvinces();
      cities.value = await _cityRepo.getCities();
      final savedCityId = await _authRepo.getSelectedCityId();
      if (savedCityId != null) {
        selectedCity.value = cities.firstWhereOrNull((c) => c.id == savedCityId);
      }
      if (selectedCity.value == null && cities.isNotEmpty) {
        selectedCity.value = cities.first;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filterCities({int? provinceId, String? query}) async {
    if (provinceId != null || provinceId == null && query == null) {
      selectedProvinceId.value = provinceId;
    }
    if (query != null) {
      searchQuery.value = query;
    }
    isLoading.value = true;
    try {
      cities.value = await _cityRepo.getCities(
        provinceId: selectedProvinceId.value,
        query: searchQuery.value,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectCity(CityModel city, {bool navigateToMain = true}) async {
    selectedCity.value = city;
    final auth = Get.find<AuthController>();
    await auth.updateSelectedCity(city.id);
    if (navigateToMain) {
      Get.offAllNamed(AppRoutes.mainShell);
    } else {
      Get.back(result: city);
    }
  }
}
