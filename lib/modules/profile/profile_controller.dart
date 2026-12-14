import 'package:get/get.dart';
import '../../app/config/app_config.dart';
import '../../data/models/place_model.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../auth/auth_controller.dart';

class ProfileController extends GetxController {
  final PlaceRepository _placeRepo = PlaceRepository();
  final ReviewRepository _reviewRepo = ReviewRepository();

  final RxList<PlaceModel> myPlaces = <PlaceModel>[].obs;
  final RxList<ReviewModel> myReviews = <ReviewModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<DataSourceMode> dataSourceMode = AppConfig.dataSourceMode.obs;
  final RxString apiBaseUrl = AppConfig.apiBaseUrl.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserActivity();
  }

  Future<void> loadUserActivity() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    isLoading.value = true;
    try {
      myPlaces.value = await _placeRepo.getUserPlaces(user.id);
      myReviews.value = await _reviewRepo.getUserReviews(user.id);
    } finally {
      isLoading.value = false;
    }
  }

  void switchDataSource(DataSourceMode mode, {String? customApiUrl}) {
    AppConfig.dataSourceMode = mode;
    dataSourceMode.value = mode;
    if (customApiUrl != null && customApiUrl.trim().isNotEmpty) {
      AppConfig.apiBaseUrl = customApiUrl.trim();
      apiBaseUrl.value = AppConfig.apiBaseUrl;
    }
    Get.snackbar(
      'منبع داده تغییر کرد',
      mode == DataSourceMode.offlineSqlite
          ? 'حالت تست آفلاین (SQLite) فعال شد'
          : 'حالت آنلاین (API: ${AppConfig.apiBaseUrl}) فعال شد',
    );
  }
}
